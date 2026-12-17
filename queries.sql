-- 01. 4,000원 이하인 메뉴의 이름과 가격을 저렴한 순서로 조회합니다.
SELECT name, price
FROM menu_items
WHERE price <= 4000
ORDER BY price ASC, menu_id ASC;

-- 02. 가장 최근에 접수한 주문 5건을 최신순으로 조회합니다.
SELECT order_id, customer_id, ordered_at
FROM orders
ORDER BY ordered_at DESC, order_id DESC
LIMIT 5;  -- SQLite에서 결과를 최대 5행으로 제한합니다.

-- 03. 이름에 '라테'가 들어가는 메뉴와 가격을 검색합니다.
SELECT name, price
FROM menu_items
WHERE name LIKE '%라테%'
ORDER BY menu_id;

-- 04. 2026년 12월 1일부터 3일까지의 주문을 조회합니다. 3일 전체를 포함하려고 4일 자정 전까지 선택합니다.
SELECT order_id, customer_id, ordered_at
FROM orders
WHERE ordered_at >= '2026-12-01 00:00:00'
  AND ordered_at < '2026-12-04 00:00:00'
ORDER BY ordered_at, order_id;

-- 05. 고객 번호가 같은 주문과 고객을 연결해 주문별 고객 이름과 주문 시각을 조회합니다.
SELECT orders.order_id, customers.name AS customer_name, orders.ordered_at
FROM orders
INNER JOIN customers ON orders.customer_id = customers.customer_id
ORDER BY orders.order_id;

-- 06. 주문별로 메뉴 이름과 수량을 조회하고, 수량에 주문 당시 단가를 곱해 금액을 계산합니다.
SELECT order_items.order_id, menu_items.name AS menu_name, order_items.quantity,
       order_items.quantity * order_items.unit_price AS amount
FROM order_items
INNER JOIN menu_items ON order_items.menu_id = menu_items.menu_id
ORDER BY order_items.order_id, order_items.menu_id;

-- 07. 모든 고객에 주문을 연결한 뒤, 주문 번호가 없는 고객만 조회합니다.
SELECT customers.customer_id, customers.name
FROM customers
LEFT JOIN orders ON customers.customer_id = orders.customer_id
WHERE orders.order_id IS NULL
ORDER BY customers.customer_id;

-- 08. 네 테이블을 연결해 아메리카노를 주문한 고객 이름과 주문별 수량을 조회합니다.
SELECT orders.order_id, customers.name AS customer_name, order_items.quantity
FROM orders
INNER JOIN customers ON orders.customer_id = customers.customer_id
INNER JOIN order_items ON orders.order_id = order_items.order_id
INNER JOIN menu_items ON order_items.menu_id = menu_items.menu_id
WHERE menu_items.name = '아메리카노'
ORDER BY orders.order_id;

-- 09. 고객별로 주문 번호를 세어 주문 횟수가 많은 순으로 조회합니다. 주문이 없으면 0건으로 표시합니다.
SELECT customers.customer_id, customers.name, COUNT(orders.order_id) AS order_count
FROM customers
LEFT JOIN orders ON customers.customer_id = orders.customer_id
GROUP BY customers.customer_id, customers.name
ORDER BY order_count DESC, customers.customer_id;

-- 10. 메뉴별로 판매 수량에 주문 당시 단가를 곱한 금액을 합산해 매출이 높은 순으로 조회합니다.
SELECT menu_items.name, SUM(order_items.quantity * order_items.unit_price) AS total_sales
FROM menu_items
INNER JOIN order_items ON menu_items.menu_id = order_items.menu_id
GROUP BY menu_items.menu_id, menu_items.name
ORDER BY total_sales DESC, menu_items.menu_id;

-- 11. 주문한 고객별로 한 번에 평균 몇 개의 상품을 주문했는지 조회합니다.
-- 먼저 한 주문에 담긴 여러 메뉴의 수량을 더한 뒤 고객별 평균을 구합니다.
SELECT customers.name, AVG(order_totals.quantity) AS avg_items_per_order
FROM customers
INNER JOIN (
    SELECT orders.customer_id, orders.order_id, SUM(order_items.quantity) AS quantity
    FROM orders
    INNER JOIN order_items ON orders.order_id = order_items.order_id
    GROUP BY orders.customer_id, orders.order_id
) AS order_totals ON customers.customer_id = order_totals.customer_id
GROUP BY customers.customer_id, customers.name
ORDER BY customers.customer_id;

-- 12. 괄호 안의 서브쿼리로 전체 메뉴의 평균 가격을 구하고, 그보다 비싼 메뉴만 조회합니다.
SELECT name, price
FROM menu_items
WHERE price > (SELECT AVG(price) FROM menu_items)
ORDER BY price DESC, menu_id;

-- 13. 아메리카노의 현재 가격을 3,500원으로 변경합니다.
UPDATE menu_items
SET price = 3500
WHERE name = '아메리카노'
RETURNING name, price;  -- SQLite 3.35 이상에서 변경된 메뉴와 가격을 바로 확인합니다.

-- 14. 11번 고객의 주문 기록이 없을 때만 해당 고객을 삭제합니다.
DELETE FROM customers
WHERE customer_id = 11
  AND NOT EXISTS (SELECT 1 FROM orders WHERE orders.customer_id = customers.customer_id)
RETURNING customer_id, name;  -- SQLite 3.35 이상에서 삭제된 고객을 바로 확인합니다.

-- 15. 기간별 주문 조회에서 모든 주문을 훑지 않고 해당 기간을 찾도록 주문 시각에 인덱스를 만듭니다.
CREATE INDEX idx_orders_ordered_at ON orders(ordered_at);
