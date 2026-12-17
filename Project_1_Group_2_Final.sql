/*
Due: 08/29
Presentation: 08/30

Capstone Project — DVD Rental Database
*/
                              
							  
							  --Section 1: DDL and DML (Scenario-Based)

--Scenario 1: A new customer walks into the store to rent a movie. You need to capture all the necessary information.

--1. Write the DDL to create a new temporary table called new_customer with appropriate fields 
      --(first_name, last_name, email, address_id, active, etc.).
	  --Assume we got the following customer information: [first name ={Abebe}, last name={Bikila}, email={abebe.bigila@gmail.com}, 
                                             --Address={2511 Said St, Dechatu District, Dire Dawa City, postal_code 459952, Ethiopia, phone 0923526544}


--Check first the following informations:
SELECT * FROM public.customer LIMIT 5;

--Script out from existing customer table to see which information is needed
/*CREATE TABLE IF NOT EXISTS public.customer
(
    --customer_id integer NOT NULL DEFAULT nextval('customer_customer_id_seq'::regclass), --The customer_id have a sequetial integer values and default value
    store_id smallint NOT NULL,--2 see below description
    first_name character varying(45) COLLATE pg_catalog."default" NOT NULL, ----need, or default
    last_name character varying(45) COLLATE pg_catalog."default" NOT NULL, ----need, or default
    email character varying(50) COLLATE pg_catalog."default", ----need, or default
    address_id smallint NOT NULL, --need see below description
    --activebool boolean NOT NULL DEFAULT true,
    --create_date date NOT NULL DEFAULT ('now'::text)::date,
    --last_update timestamp without time zone DEFAULT now(),
    active integer,  ----need, value = 1
  
)*/

--The store_id is NOT NULL, so we need this data: There are two records for store_id[1,2], so we use store_id --{2}
SELECT * FROM public.store;

--We have (first_name, last_name, email) data
--The address is also need and add record on the address table and pass the address_id for customer table
SELECT COUNT(*) FROM public.customer; --599
SELECT COUNT(*) FROM public.address; --603

SELECT * FROM public.customer c
RIGHT JOIN public.address d
ON c.address_id = d.address_id
WHERE c.address_id IS NULL
--From the above script, I notice that there are four address in the address table [d.address_id 1,2 3 & 4] 
--are with out customer record, those address_ids ares for store or stafff, the new customer we need address.
--First check the address table script to decide which record is needed
SELECT * FROM public.address LIMIT 5;

--Script out from existing address table to see which information is needed
/*CREATE TABLE IF NOT EXISTS public.address
(
    --address_id integer NOT NULL DEFAULT nextval('address_address_id_seq'::regclass), --Autho generated
    address character varying(50) COLLATE pg_catalog."default" NOT NULL, -- need, or default
    --address2 character varying(50) COLLATE pg_catalog."default", --It can be Null
    district character varying(20) COLLATE pg_catalog."default" NOT NULL, --need, or default
    city_id smallint NOT NULL, --need from city table I choose 3, see below description
    postal_code character varying(10) COLLATE pg_catalog."default", --need, or default
    phone character varying(20) COLLATE pg_catalog."default" NOT NULL, --need, or default
    --last_update timestamp without time zone NOT NULL DEFAULT now(), --Autho current time 
  
)*/

--Lets check the city table
SELECT * FROM public.city LIMIT 5;

--Script out from existing city table to see which information is needed
/*CREATE TABLE IF NOT EXISTS public.city
(
    --city_id integer NOT NULL DEFAULT nextval('city_city_id_seq'::regclass), --Autho
    city character varying(50) COLLATE pg_catalog."default" NOT NULL, --need, or default
    country_id smallint NOT NULL, --need from country table 
    --last_update timestamp without time zone NOT NULL DEFAULT now(),
)*/

/*If the customer is live in one of the city we can choose one city_id, 
if not we going to add a new city associate with the county for this customer:*/

--Lets check the country table
SELECT * FROM public.country LIMIT 5;

-- The customer country is Ethiopia, so lets check if Ethiopia is in a county table
SELECT * FROM public.country  
WHERE country ILIKE ('E%');
--"country_id"	"country"	"last_update"
--   31	        "Ethiopia"	"2006-02-15 09:44:00"

--Lets insert the customer city data in the city table(city,country_id) 
INSERT INTO public.city(city,country_id)
    VALUES('Dire Dawa', 31);

SELECT * FROM public.city WHERE city = 'Dire Dawa';
/*"city_id"	  "city"	"country_id"	"last_update"
     601	"Dire Dawa"	      31	  "2026-08-15 11:01:34.609441"*/
	  
--Lets insert the customer address data in the address table 
INSERT INTO public.address(address, district, city_id, postal_code, phone)
      VALUES('2511 Said st', 'Dechatu', '601', '459952', '0923526544');
	  
SELECT * FROM public.address WHERE city_id = 601;
--address_id = 606

--##The necessary information from the new client is(Store_id,first_name, last_name, email, address_id, active)
--First check the customer table

SELECT * FROM public.customer LIMIT 1;

---------------------------OPTION_1A, Manually write the script to create a temporarly table-----------------------
			 
CREATE TEMP TABLE new_customer_1 
(
    Store_id smallint
  , first_name character varying(45)
  , last_name character varying(45)
  , email character varying(50)
  , address_id smallint
  , active integer
);

SELECT * FROM new_customer_1 


--2. Insert a record for the new customer data into the new_customer table.
INSERT INTO new_customer_1 (Store_id, first_name, last_name, email, address_id, active)
VALUES (2, 'Abebe', 'Bikila','abebe.bikila@gmail.com', 606, 1);

SELECT * FROM new_customer_1; 


--3. Insert the customer into the main customer table based on the record in new_customer.
INSERT INTO customer(Store_id, first_name, last_name, email, address_id, active)
SELECT Store_id, first_name, last_name, email, address_id, active FROM new_customer_1;

--To check the inserted data
SELECT * FROM public.customer
ORDER BY customer_id DESC
LIMIT 5;
--customer_id =601
  --------------------------------------OPTION_1B, using views-------------------------------------
CREATE VIEW vw_new_customer AS
SELECT Store_id 
  , first_name 
  , last_name 
  , email 
  , address_id 
  , active 
FROM public.customer

SELECT * FROM vw_new_customer
--DROP VIEW vw_new_customer;

--I use diferent record to for this option

--2. Insert a record for the new customer into the vw_new_customer view.
INSERT INTO vw_new_customer (Store_id, first_name, last_name, email, address_id, active)
VALUES (1, 'Derartu', 'Tulu','derartu.tulu@gmail.com', 606, 1);

--To check the inserted data
SELECT * FROM vw_new_customer;


SELECT * FROM public.customer--The customer data is directly insert in to main customer table
ORDER BY customer_id DESC
LIMIT 5;
--customer_id =602
  ----------------------------------------------------------------------------

--4. Simulate a new rental:
--Insert a new record into the rental table for this customer, including rental date, inventory_id (assume it's available), and staff_id.
SELECT * FROM public.rental

--Check the inventory table 
SELECT * FROM public.inventory
--we have inventory_id In [1-1000], the customer rent film inventory_id= 689

--Check the staff table 
SELECT * FROM public.staff
--The staff_id is NOT NULL, so we need this data: There are two records for store_id[1,2], so we use staff_id 2(Jon)


--Script out from existing rental table to see which information is needed.
/*CREATE TABLE IF NOT EXISTS public.rental
(
    --rental_id integer NOT NULL DEFAULT nextval('rental_rental_id_seq'::regclass),
    rental_date timestamp without time zone NOT NULL,--use current date now()
    inventory_id integer NOT NULL,-- choose 689
    customer_id smallint NOT NULL,--601
    --return_date timestamp without time zone,-- it is not returned yet
    staff_id smallint NOT NULL,--2
    last_update timestamp without time zone NOT NULL DEFAULT now(),

)*/

--Insert a new record into the rental table for this customer, including rental date[use current date now()],
--inventory_id (assume it's available)[689], and staff_id[2].

INSERT INTO public.rental(rental_date, inventory_id, customer_id, staff_id, last_update)
      VALUES(now(), 689, 601, 2, now());

--To check the inserted data
SELECT * FROM public.rental WHERE customer_id=601; --rental_id = 16050


--5. Insert a corresponding payment record into the payment table for this rental, recording the amount and payment date.
SELECT * FROM public.payment

--To decide the amount
SELECT MIN(amount), MAX(amount) FROM public.payment --MIN=0, MAX=11.99

SELECT *
FROM public.rental p
JOIN public.payment r
ON p.rental_id = r.rental_id
WHERE inventory_id = 689
--We have two payment record(staff_id 2 =$2.99, and staff_id 1=$3.99) i use 2.99

--Script out from existing rental table to see which information is needed.
/*CREATE TABLE IF NOT EXISTS public.payment
(
    --payment_id integer NOT NULL DEFAULT nextval('payment_payment_id_seq'::regclass),
    customer_id smallint NOT NULL,--601
    staff_id smallint NOT NULL,--2
    rental_id integer NOT NULL,--16050
    amount numeric(5,2) NOT NULL,2.99
    payment_date timestamp without time zone NOT NULL,--now()
 
)*/

--Insert a corresponding payment record into the payment table
INSERT INTO public.payment(customer_id, staff_id,rental_id,amount,payment_date)
VALUES(601,2,16050,2.99,now());

--To check the inserted data
SELECT * FROM public.payment
WHERE customer_id=601; --Payment_id = 32099



--Scenario 2: A new film is released and needs to be added to the system.
--6. Create a temporary table new_film with fields such as title, description, release_year, language_id, rental_duration, rental_rate, length, replacement_cost, and rating.
 
 SELECT * FROM public.film
 LIMIT 50;
/*
--About tsvector & tsquery
 SELECT to_tsvector('visualize, understand, and explore data using python')
 --'data':5 'explor':4 'python':7 'understand':2 'use':6 'visual':1

 SELECT to_tsquery('The & machine & learning');
 --'machin' & 'learn'

-- -- Concat title 'Academy Dinosaur' and description, using 'english' config to drop stop words
SELECT to_tsvector('english', 'Academy Dinosaur' || ' ' || 'A Epic Drama of a Feminist And a Mad Scientist who must Battle a Teacher in The Canadian Rockies')
 --'academi':1 'battl':15 'canadian':20 'dinosaur':2 'drama':5 'epic':4 'feminist':8 'mad':11 'must':14 'rocki':21 'scientist':12 'teacher':17
 --So enter this a s input : to_tsvector('english', 'Academy Dinosaur' || ' ' || 'A Epic Drama of a Feminist And a Mad Scientist who must Battle a Teacher in The Canadian Rockies')
 */
  --Script out from existing rental table to see which information is needed.
/*CREATE TABLE IF NOT EXISTS public.film
(
    film_id integer NOT NULL DEFAULT nextval('film_film_id_seq'::regclass),
    title character varying(255) COLLATE pg_catalog."default" NOT NULL, --need, or default
    description text COLLATE pg_catalog."default", --need, or default
    release_year year, --need_it released 2026
    language_id smallint NOT NULL, --need from language table
    rental_duration smallint NOT NULL DEFAULT 3, --need, or default
    rental_rate numeric(4,2) NOT NULL DEFAULT 4.99, --need, or default
    length smallint, --need
    replacement_cost numeric(5,2) NOT NULL DEFAULT 19.99, --need, or default
    rating mpaa_rating DEFAULT 'G'::mpaa_rating, --need, or default
    last_update timestamp without time zone NOT NULL DEFAULT now(),
    special_features text[] COLLATE pg_catalog."default", --need, or default
    fulltext tsvector NOT NULL, --need
   
   )*/

-- Check the language table to get the language_id
SELECT * FROM public.language

--Lets insert Amharic language in the language table
INSERT INTO public.language(name)
VALUES('Amharic');

--Check the inserted record
SELECT * FROM public.language; --language_id = 7, name=Amharic

--Check the rental_duration range from film table
SELECT MIN(rental_duration), MAX(rental_duration) 
FROM public.film --Min=3, Max=7, I choose default 3

--Check the rental_rate range from film table
SELECT MIN(rental_rate), MAX(rental_rate) 
FROM public.film --Min=0.99, Max=4.99, It is a new movie so I choose default 4.99

--Check the length range from film table, the data is depend the film length
SELECT MIN(length), MAX(length) 
FROM public.film --Min=46, Max=185, The film is 120 minuet lengths.

--Check the replacement_cost range from film table
SELECT MIN(replacement_cost), MAX(replacement_cost) 
FROM public.film --Min=9.99, Max=29.99, The film replacement cost = 25.

--Check the rating types from film table
SELECT DISTINCT rating 
FROM public.film --G,PG-13, PG, R AND NC-17  I choose default G.

--Check the special_features column from film table
SELECT DISTINCT special_features 
FROM public.film -- There are 15 types, I choose default.

--Check the fulltext column from film table
SELECT DISTINCT fulltext 
FROM public.film -- There are 1000 types.
--So enter this a s input : to_tsvector('english', 'Tikur Abay' || ' ' || 'A documentary about the Abay River exploring East Africa’s water politics and the countries affected by its journey from Ethiopia through Sudan to Egypt.')



           --OPTION_1A, Manually write the script to create a temporarly table
CREATE TEMP TABLE new_film_1 
(
    title character varying(255), --need, or default, 'Tikur Abay'
    description text, --need, or default
    release_year year, --need_it released 2026
    language_id smallint, --need from language table, 7
    --rental_duration smallint NOT NULL DEFAULT 3, --need, or default
    --rental_rate numeric(4,2) NOT NULL DEFAULT 4.99, --need, or default
    length smallint, --need, 120
    replacement_cost numeric(5,2) NOT NULL DEFAULT 19.99, --need, or default, 25
    --rating mpaa_rating DEFAULT 'G'::mpaa_rating, --need, or default
    --last_update timestamp without time zone NOT NULL DEFAULT now(),
    --special_features text[] COLLATE pg_catalog."default", --need, or default
    fulltext tsvector --need
);

--Check the table
SELECT * FROM new_film_1

--7. Insert a record for the new film into new_film table.
INSERT INTO new_film_1(title, description, release_year, language_id, length, replacement_cost,fulltext)
VALUES ('Tikur Abay', 
  'A documentary about the Abay River exploring East Africa’s water politics and the countries affected by its journey from Ethiopia through Sudan to Egypt',
  '2026', 7, 120, 25, 
  to_tsvector('english', 'Tikur Abay' || ' ' || 'A documentary about the Abay River exploring East Africa’s water politics and the countries affected by its journey from Ethiopia through Sudan to Egypt.')
);

--Check the inserted record
SELECT * FROM new_film_1
WHERE title ILIKE 'Tikur Abay';


--8. Insert the new film into the main film table using the data from new_film.
INSERT INTO public.film(title, description, release_year, language_id, length, replacement_cost,fulltext)
 SELECT title, description, release_year, language_id, length, replacement_cost,fulltext FROM new_film_1;

--Check the inserted record
SELECT * FROM public.film
WHERE title ILIKE 'Tikur Abay';

--update the special_features column with  this:{Trailers,Commentaries}
UPDATE public.film
SET special_features = '{Trailers,Commentaries}'
WHERE title ILIKE 'Tikur Abay';

--Check the inserted record
SELECT * FROM public.film
WHERE title ILIKE 'Tikur Abay';


--9. Add inventory: insert 3 available copies of this new film into the inventory table, assigning them to different store locations.
--Check the inventory table
SELECT * FROM public.inventory;

/*Script out from existing inventory table to see which information is needed.
CREATE TABLE IF NOT EXISTS public.inventory
(
    --inventory_id integer NOT NULL DEFAULT nextval('inventory_inventory_id_seq'::regclass),
    film_id smallint NOT NULL,--1001
    store_id smallint NOT NULL,--1 and 2
    --last_update timestamp without time zone NOT NULL DEFAULT now(),
 
       
);*/

--Insert a record for the inventory table.
INSERT INTO public.inventory(film_id,store_id)
VALUES (1001, 1);

--Check the inserted record
SELECT * FROM public.inventory WHERE film_id = 1001; --inventory_id=4582

--Insert a multiple record for the inventory table.
INSERT INTO public.inventory(film_id,store_id)
VALUES (1001, 1),(1001,2);

--Check the inserted record
SELECT * FROM public.inventory WHERE film_id = 1001; --inventory_id=4583, 4584



                         --SECTION 2
--Section 2: DQL — Data Query Language (SELECT, WHERE, Aggregates, GROUP BY, HAVING, ORDER BY, JOINS, Subqueries)

--General Analysis
--8. List the top 10 longest movies along with their length and title.
SELECT title, length
FROM public.film
ORDER BY length DESC
LIMIT 10;

--9. Find all customers who have rented more than 10 movies.
SELECT c.customer_id, CONCAT(first_name, ' ' ,last_name)AS full_name, COUNT(r.rental_id) AS number_of_film_rented
FROM public.customer c
LEFT JOIN public.rental r
ON c.customer_id = r.customer_id
GROUP BY c.customer_id
HAVING COUNT(r.rental_id) > 10
ORDER BY COUNT(r.rental_id), c.customer_id; 
--599

--10. Get the average rental rate for each movie rating (G, PG, R, etc.).
SELECT DISTINCT rating, ROUND(AVG(rental_rate), 2) AS average_rental_rate
FROM public.film
GROUP BY rating
ORDER BY average_rental_rate;


--11. Find the top 5 cities with the most customers.
SELECT ct.city_id, ct.city, COUNT(cu.customer_id)
FROM public.city ct
LEFT JOIN public.address ad
ON ct.city_id = ad.city_id
LEFT JOIN public.customer cu
ON ad.address_id = cu.address_id
GROUP BY ct.city_id, ct.city
ORDER BY COUNT(cu.customer_id) DESC
LIMIT 5;

--12. Show the total revenue (payment amount) collected by each staff member.
--SELECT TO_CHAR(12345.89, '9,999,999.99')
--SELECT TO_CHAR(1234567.89, 'FM9,999,999.99')
--SELECT TO_CHAR(1234567.89, 'FM9G999G999D99');
SELECT S.staff_id, CONCAT(first_name, ' ' ,last_name) AS full_name, TO_CHAR(SUM(amount), '9,999,999.99') AS total_revenue
FROM public.payment p
JOIN public.staff s
ON p.staff_id = s.staff_id
GROUP BY S.staff_id, CONCAT(first_name, ' ' ,last_name)
ORDER BY S.staff_id

--13. Retrieve the 10 most rented films along with how many times each was rented.
SELECT f.film_id, f.title, COUNT(rental_id) AS rented_count
FROM public.film f
LEFT JOIN public.inventory i
ON f.film_id = i.film_id
JOIN public.rental r
ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
ORDER BY rented_count DESC
LIMIT 10;

--14. Find the customer who has spent the most in total payments.
SELECT c.customer_id,  CONCAT(first_name,' ' , last_name) AS full_name, SUM(amount) AS total_payment
FROM public.customer c
JOIN public.payment p
ON c.customer_id = p.customer_id
GROUP BY c.customer_id
ORDER BY SUM(amount) DESC
LIMIT 1;

--15. List all movies that have never been rented.
SELECT DISTINCT f.film_id, f.title,r.rental_id
FROM public.film f
LEFT JOIN public.inventory i
ON f.film_id = i.film_id
LEFT JOIN public.rental r
ON i.inventory_id = r.inventory_id
WHERE r.rental_id IS NULL
--GROUP BY f.film_id, f.title, r.rental_id
--ORDER BY rented_count DESC

--44

 /*
DQL Case Study Questions
Case Study 1: Customer Behavior Analysis
 A marketing team wants to identify loyal customers to send special discount offers.

Write a query to find customers who rented more than 20 movies and spent more than $100 in total.
Return their full name, email, total rentals, and total amount paid.
Sort the results by the total amount spent, highest first.*/

SELECT CONCAT(c.first_name, ' ' ,c.last_name) AS full_name, c. email,  COUNT(r.rental_id) AS total_rentals, SUM(amount) AS total_amount_paid
FROM public.customer c
LEFT JOIN public.rental r
ON c.customer_id = r.customer_id
LEFT JOIN public.payment p
ON r.rental_id = p.rental_id
GROUP BY CONCAT(c.first_name, ' ' ,c.last_name), c. email
HAVING COUNT(r.rental_id) > 20 AND SUM(amount) > 100
ORDER BY total_amount_paid DESC
 
 --297

/*
Case Study 2: Film Performance Review
 The store manager wants to know which movies are underperforming and might be removed from inventory.

Find all films that have been rented fewer than 5 times.
Return the film title, rental count, and average rental rate for each.
Sort the result by rental count, lowest first, and limit to 20 films.
(edited)*/

SELECT f.title, COUNT(r.rental_id) AS rental_count, ROUND(AVG(f.rental_rate), 2) AS average_rental_rate 
FROM public.film f
LEFT JOIN public.inventory i
ON f.film_id = i.film_id
LEFT JOIN public.rental r
ON i.inventory_id = r.inventory_id
GROUP BY f.title
HAVING COUNT(r.rental_id) < 5
ORDER BY rental_count
LIMIT 20;

