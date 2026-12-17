-- 01. 4,000원 이하인 메뉴의 이름과 가격을 저렴한 순서로 조회합니다.
SELECT name, price
FROM menu_items
WHERE price <= 4000
ORDER BY price ASC, menu_id ASC;
