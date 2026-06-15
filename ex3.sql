CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          product_name VARCHAR(100),
                          stock INT,
                          price NUMERIC(10,2)
);

CREATE TABLE orders (
                        order_id SERIAL PRIMARY KEY,
                        customer_name VARCHAR(100),
                        total_amount NUMERIC(10,2),
                        created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
                             order_item_id SERIAL PRIMARY KEY,
                             order_id INT REFERENCES orders(order_id),
                             product_id INT REFERENCES products(product_id),
                             quantity INT,
                             subtotal NUMERIC(10,2)
);

INSERT INTO products (product_name, stock, price) VALUES
('Laptop', 10, 999.99),
('Smartphone', 20, 499.99),
('Headphones', 30, 199.99);

INSERT INTO orders (customer_name, total_amount) VALUES
('Nguyen Van A', 1499.98),
('Nguyen Van B', 699.99);

INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES
(1, 1, 1, 999.99),
(1, 2, 1, 499.99),
(2, 3, 2, 399.98);

BEGIN;
DO
$$
    DECLARE
        stock_1 INT;
        stock_2 INT;
        v_order_id INT;
    BEGIN
        SELECT stock INTO stock_1 FROM products WHERE product_id = 1;
        SELECT stock INTO stock_2 FROM products WHERE product_id = 2;

        IF stock_1 < 2 OR stock_2 < 1 THEN
            RAISE EXCEPTION 'Khong du hang trong kho';
        END IF;
        INSERT INTO orders (customer_name, total_amount) VALUES ('Nguyen Van A', 2499.97)
        RETURNING order_id INTO v_order_id;

        INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES
        (v_order_id, 1, 2, 1999.98),
        (v_order_id, 2, 1, 499.99);


        UPDATE products SET stock = stock - 2 WHERE product_id = 1;
        UPDATE products SET stock = stock - 1 WHERE product_id = 2;
    END;
$$;
COMMIT;

ROLLBACK;

UPDATE products
SET stock = 0
WHERE product_id = 2;


INSERT INTO orders(customer_name,total_amount)
VALUES ('Nguyen Van A',30200000);

UPDATE products
SET stock = stock - 2
WHERE product_id = 1;


UPDATE products
SET stock = stock - 1
WHERE product_id = 2
AND stock >= 1;

SELECT * FROM products;
SELECT o.order_id, o.customer_name, o.total_amount, oi.product_id, oi.quantity, oi.subtotal
FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.customer_name = 'Nguyen Van A';