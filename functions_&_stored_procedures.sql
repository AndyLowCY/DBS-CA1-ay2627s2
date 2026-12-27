-- ============================================
-- CREATE NEW review AND comment TABLES
-- ============================================

DROP TABLE IF EXISTS public.review CASCADE;
DROP TABLE IF EXISTS public.comment CASCADE;

CREATE TABLE public.review (
	id SERIAL PRIMARY KEY,
	member_id INTEGER NOT NULL,
	product_id INTEGER NOT NULL,
    sale_order_item_id INTEGER NOT NULL,
    rating INTEGER NOT NULL,
	review_text VARCHAR(1000),
	last_updated TIMESTAMP WITHOUT TIME ZONE NOT NULL,
	CONSTRAINT fk_review_member FOREIGN KEY (member_id) REFERENCES public.member(id),
	CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES public.product(id),
    CONSTRAINT fk_review_sale_order_item FOREIGN KEY (sale_order_item_id) REFERENCES public.sale_order_item(id)
);

CREATE TABLE public.comment (
	id SERIAL PRIMARY KEY,
	member_id INTEGER NOT NULL,
	review_id INTEGER NOT NULL,
	comment_replied_id INTEGER,
	comment_text VARCHAR(1000) NOT NULL,
	posted_on TIMESTAMP WITHOUT TIME ZONE NOT NULL,
	CONSTRAINT fk_comment_member FOREIGN KEY (member_id) REFERENCES public.member(id),
	CONSTRAINT fk_comment_review FOREIGN KEY (review_id) REFERENCES public.review(id) ON DELETE CASCADE,
	CONSTRAINT fk_comment_comment_replied FOREIGN KEY (comment_replied_id) REFERENCES public.comment(id)
);

-- ============================================
-- SEED NEW review AND comment TABLES 
-- ============================================
INSERT INTO public.review (id, member_id, product_id, sale_order_item_id, rating, review_text,	last_updated) VALUES
(1, 2, 1, 1, 5, 'Useful for my 500ml purposes.', '2025-01-06 18:00:00'),
(2, 2, 5, 2, 5, 'Useful for my 600ml purposes.', '2025-01-06 18:30:00'),
(3, 2, 11, 28, 4, 'Useful, but I would recommend the classic variant.', '2025-03-02 18:00:00'),
(4, 3, 11, 50, 5, 'The family and I love it.', '2025-05-07 14:00:00');

INSERT INTO public.comment (id, member_id, review_id, comment_replied_id, comment_text, posted_on) VALUES
(1, 3, 3, NULL, 'Why would you recommend the classic version over this?', '2025-05-07 14:10:00'),
(2, 2, 3, 1, 'I just think the black version is more boring.', '2025-05-07 14:20:00'),
(3, 3, 3, 2, 'Fair enough.', '2025-05-07 14:30:00');



-- ============================================
-- Database queries for my reference, NOT FINAL OR PERTAINING TO ANY TASK
-- ============================================

-- Drafts for stored procedures/functions:

-- Create Review (for create_review)
INSERT INTO public.review 
(id, member_id, product_id, sale_order_item_id, rating, review_text, last_updated) 
VALUES
(?, ?, ?, ?, ?, '?', CURRENT_TIMESTAMP);

-- Update Review (for update_review)
UPDATE public.review 
SET 
product_id = ?, 
sale_order_item_id = ?,
rating = ?,
review_text = '?',
last_updated = CURRENT_TIMESTAMP VALUES
WHERE id = ? AND member_id = ?;

-- Delete Review (for delete_review)
DELETE FROM public.review 
WHERE id = ? AND member_id = ?;

-- Get Member Reviews (for get_reviews)
SELECT * FROM public.review 
WHERE member_id = ?;

-- Create comment (for create_comment)
INSERT INTO public.comment 
(id, member_id, review_id, comment_replied_id, comment_text, posted_on) 
VALUES
(?, ?, ?, ?, '?', CURRENT_TIMESTAMP);

-- Get comments (for get_comments)
SELECT * FROM public.review 
WHERE review_id = ?;

-- Delete comment (for delete_comment)
DELETE FROM public.review 
WHERE id = ? AND member_id = ?;

-- Get info (for get_sale_order_summary)
SELECT 
so.id "ORDER ID",
so.order_datetime "ORDER DATE",
m.username "CUSTOMER NAME",
m.gender "GENDER",
p.name "PRODUCT NAME",
p.product_type "CATEGORY",
soi.quantity "QTY",
p.unit_price "UNIT PRICE",
p.unit_price * soi.quantity "TOTAL AMOUNT", 
so.status "STATUS"
FROM sale_order_item soi
JOIN product p 
ON soi.product_id = p.id
JOIN sale_order so 
ON soi.sale_order_id = so.id
JOIN member m 
ON so.member_id = m.id;
WHERE ? = ?
ORDER BY ? ASC;

-- ============================================

-- Select sale order items with details of the member, prodect, and order.
SELECT 
soi.id "sale_order_item_id",
so.id "sale_order_id", 
m.id "member_id", 
m.username "member_name",
mr.name "member_role",
p.id "product_id", 
p.name "product_name",
soi.quantity "ordered_quantity"
FROM sale_order_item soi
JOIN product p 
ON soi.product_id = p.id
JOIN sale_order so 
ON soi.sale_order_id = so.id
JOIN member m 
ON so.member_id = m.id
JOIN member_role mr
ON m.role = mr.id;

-- ============================================

-- Select products a member has bought.
SELECT
p.id "product_id", 
p.name "product_name"
FROM product p
WHERE p.id IN (
	SELECT product_id
	FROM sale_order_item
	WHERE sale_order_id IN (
		SELECT id
		FROM sale_order
		WHERE member_id = 2
	)
);