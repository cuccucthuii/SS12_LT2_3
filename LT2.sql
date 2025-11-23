CREATE TABLE products
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(50),
    stock      INT
);

CREATE TABLE sales
(
    sale_id    SERIAL PRIMARY KEY,
    product_id INT REFERENCES products (product_id),
    quantity   INT
);

INSERT INTO products (name, stock)
VALUES ('Laptop Dell', 50),
       ('Mouse Quang', 120),
       ('Ban Phim Co', 80),
       ('Tai Nghe Bluetooth', 45);

INSERT INTO sales (product_id, quantity)
VALUES (1, 5),  -- Bán 5 chiếc Laptop Dell
       (2, 10), -- Bán 10 chiếc Mouse Quang
       (3, 3),  -- Bán 3 chiếc Ban Phim Co
       (1, 2),  -- Bán thêm 2 chiếc Laptop Dell
       (4, 8); -- Bán 8 chiếc Tai Nghe Bluetooth

create function fn_checl_stock()
    returns trigger
    language plpgsql
as
$$
    declare
        stock_pro int;
begin
    select stock into stock_pro from products where product_id = new.product_id;

    if new.quantity > stock_pro then
        raise exception 'So luong khong du';
    else
        update products set stock = stock - new.quantity where product_id = new.product_id;

        return new;
    end if;

end;
$$;

create trigger tg_check_stock
    BEFORE insert
    on sales
    for each row
execute function fn_checl_stock();

insert into sales(product_id, quantity)
values (1,52);

insert into sales(product_id, quantity)
values (1,10);