# 카페 주문 관리 | SQLite 실습

고객 한 명이 여러 번 주문하고, 한 주문에 여러 메뉴를 담는 카페를 모델링했습니다.
SQLite CLI에서 테이블 생성부터 샘플 입력, 조회, 수정, 삭제, 인덱스 생성까지 실습합니다.

## 실행 방법

SQLite 3.35 이상이 필요합니다. 13번과 14번에서 변경된 행을 바로 보여 주는 `RETURNING`을 사용합니다.
실습에 사용한 버전은 3.43.2입니다.

프로젝트 폴더에서 아래 명령을 실행하세요.

```bash
sqlite3 -bail -header :memory: <<'SQL'
.read schema.sql
.read seed.sql
.read queries.sql
PRAGMA index_list('orders');
PRAGMA foreign_key_check;
PRAGMA integrity_check;
SQL
```

매번 빈 임시 데이터베이스에서 시작하며 종료하면 데이터가 사라집니다.
마지막에 인덱스 이름 `idx_orders_ordered_at`이 보이고, 외래 키 오류가 없으면 별도 오류 행 없이 `ok`가 나옵니다.

## 파일과 실행 순서

1. [schema.sql](schema.sql)에서 외래 키 검사를 켜고 테이블 4개를 만듭니다.
2. [seed.sql](seed.sql)에서 고객과 메뉴를 먼저 입력한 뒤 주문과 주문 상세를 입력합니다.
3. [queries.sql](queries.sql)에서 핵심 쿼리 15개를 순서대로 실행합니다.
4. [results](results/)에서 번호별 실행 결과를 확인합니다.

## 테이블과 관계

| 테이블 | 역할 | 처음 입력한 행 수 | 기본 키(PK) |
|---|---|---:|---|
| customers | 고객 정보 | 11 | customer_id |
| menu_items | 메뉴와 현재 가격 | 10 | menu_id |
| orders | 주문 고객과 주문 시각 | 12 | order_id |
| order_items | 주문별 메뉴, 수량, 주문 당시 단가 | 18 | order_id와 menu_id의 조합 |

기본 키는 각 행을 구분합니다. 외래 키(FK)는 다른 테이블의 기본 키를 참조합니다.
예를 들어 고객 이름은 고객 테이블에 한 번만 저장하고 주문에는 고객 번호를 기록합니다.
SQLite에서는 접속할 때마다 `PRAGMA foreign_keys = ON`으로 외래 키 검사를 켜야 합니다.

| 1쪽 | 여러 행이 연결되는 N쪽 | 의미 |
|---|---|---|
| customers.customer_id | orders.customer_id | 한 고객이 여러 번 주문할 수 있습니다. |
| orders.order_id | order_items.order_id | 한 주문에 여러 메뉴를 담을 수 있습니다. |
| menu_items.menu_id | order_items.menu_id | 같은 메뉴가 여러 주문에 포함될 수 있습니다. |

고객 이메일은 `NOT NULL`과 `UNIQUE`로 누락과 중복을 막습니다.
가격과 수량은 `CHECK`로 양수만 허용합니다. 같은 주문에서 같은 메뉴는 수량으로 표시합니다.

## 핵심 쿼리와 실행 결과

번호를 누르면 해당 쿼리의 결과가 열립니다.

| 구분 | 번호와 내용 |
|---|---|
| 기본 조회 4개 | [01](results/01.txt) 4,000원 이하 메뉴 · [02](results/02.txt) 최근 주문 5건 · [03](results/03.txt) 라테 검색 · [04](results/04.txt) 기간별 주문 |
| 조인 4개 | [05](results/05.txt) 주문 고객 · [06](results/06.txt) 주문별 메뉴와 금액 · [07](results/07.txt) 미주문 고객 · [08](results/08.txt) 아메리카노 주문 내역 |
| 집계 3개 | [09](results/09.txt) 고객별 주문 횟수 · [10](results/10.txt) 메뉴별 매출 · [11](results/11.txt) 고객별 주문 한 건당 평균 상품 수량 |
| 서브쿼리 | [12](results/12.txt) 평균 가격보다 비싼 메뉴 |
| 수정과 삭제 | [13](results/13.txt) 아메리카노 가격 변경 · [14](results/14.txt) 주문 기록이 없는 11번 고객 삭제 |
| 인덱스 | [15](results/15.txt) 주문 시각 인덱스 생성 확인과 04번 조회의 실행 계획 |

01~12번은 변경 전 데이터를 조회합니다. 13번에서 아메리카노 가격을 3,500원으로 바꿔도
기존 주문은 주문 당시 단가인 3,000원을 유지합니다. 14번 실행 후 고객은 10명입니다.

15번의 `CREATE INDEX`는 결과 행을 출력하지 않습니다. 인덱스가 있으면 04번에서 주문 시각으로 검색할 범위를 좁힐 수 있습니다.
아래 명령은 인덱스를 만든 뒤 04번 조회에 인덱스가 쓰이는지 확인합니다.
SQLite 버전과 데이터에 따라 실행 계획은 달라질 수 있습니다.

```bash
sqlite3 -bail -header :memory: <<'SQL'
.read schema.sql
.read seed.sql
.output /dev/null
.read queries.sql
.output stdout
PRAGMA index_list('orders');
EXPLAIN QUERY PLAN
SELECT order_id, customer_id, ordered_at
FROM orders
WHERE ordered_at >= '2026-12-01 00:00:00'
  AND ordered_at < '2026-12-04 00:00:00'
ORDER BY ordered_at, order_id;
SQL
```
