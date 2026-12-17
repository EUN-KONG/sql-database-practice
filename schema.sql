-- SQLite에서는 접속할 때마다 외래 키 검사를 켜야 합니다.
PRAGMA foreign_keys = ON;

-- 고객 번호로 고객을 구분하고 같은 이메일의 중복 가입을 막습니다.
CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE
);

-- 메뉴 가격은 원 단위로 저장합니다.
CREATE TABLE menu_items (
    menu_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    price INTEGER NOT NULL CHECK (price > 0)
);

-- 한 고객이 여러 번 주문할 수 있습니다. 주문 시각은 'YYYY-MM-DD HH:MM:SS'로 기록합니다.
CREATE TABLE orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    ordered_at TEXT NOT NULL
);

-- 한 주문에 여러 메뉴를 담고, 같은 메뉴는 수량으로 표시합니다.
-- 메뉴 가격이 바뀌어도 이전 주문 금액을 알 수 있도록 주문 당시 단가를 저장합니다.
CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    menu_id INTEGER NOT NULL REFERENCES menu_items(menu_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, menu_id)
);
