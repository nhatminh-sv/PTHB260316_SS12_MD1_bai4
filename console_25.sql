create table products (
    product_id serial primary key ,
    name varchar(50) ,
    stock int,
    price numeric
);
create table sales (
    sale_id serial primary key ,
    product_id int references products(product_id),
    quantity int
);
/*
 Viết TRIGGER BEFORE INSERT để kiểm tra tồn kho
Thử thêm các đơn hàng vượt quá tồn kho và quan sát Trigger hoạt động
 */
create or replace function check_stock ()
returns trigger as $$
    declare
        v_stock int;
    begin
        select stock into v_stock
        from products
        where product_id= new.product_id;
        if new.quantity > v_stock then
            raise exception 'khong du hang trong kho ';
        end if;
        return new;
    end;
    $$ language plpgsql;
create trigger trg_check_stock
    before insert on sales
    for each row
    execute function check_stock();
insert into products(name, stock)
values ('laptop','10'),
       ('chuot','4');
insert into sales(product_id, quantity)
values (1,3);
select *from sales;
/*
 Dùng bảng products và sales từ bài tập 2
Viết TRIGGER AFTER INSERT để giảm số lượng stock trong products
Thêm đơn hàng và kiểm tra products để thấy số lượng tồn kho giảm đúng
 */
 create or replace function update_stock()
returns trigger as $$
    begin
        update products
        set stock = stock - new.quantity
        where product_id = new.product_id;
        return new;
    end;
    $$ language plpgsql;
create trigger trg_update_stock
    after insert on sales
    for each  row
    execute function update_stock();
INSERT INTO sales(product_id, quantity)
VALUES (1, 3);
select * from products;
/*
 Viết TRIGGER BEFORE INSERT để tự động tính total_amount
Thêm vài đơn hàng và kiểm tra cột total_amount
 */
create table orders (
    order_id serial primary key  ,
    product_id int references products(product_id),
    quantity int ,
    total_amount numeric
);
CREATE OR REPLACE FUNCTION calc_total()
    RETURNS TRIGGER AS $$
DECLARE
    v_price NUMERIC;
BEGIN
    -- lấy giá sản phẩm
    SELECT price INTO v_price
    FROM products
    WHERE product_id = NEW.product_id;

    -- tính tổng tiền
    NEW.total_amount := v_price * NEW.quantity;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_calc_total
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION calc_total();
INSERT INTO products(name, price, stock)
VALUES
    ('Laptop', 1000, 10),
    ('Chuột', 50, 20);
INSERT INTO orders(product_id, quantity)
VALUES (1, 2);
SELECT * FROM orders;
ALTER TABLE products
    ADD COLUMN price NUMERIC;