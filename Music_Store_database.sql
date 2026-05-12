CREATE DATABASE Music_Store;
USE Music_Store;

-- 1.Employee Table
CREATE TABLE Employee (
EmployeeId INT auto_increment PRIMARY KEY,
First_name VARCHAR(50) NOT NULL,
Last_name VARCHAR(50)NOT NULL,
Title VARCHAR(50),
reports_to INT,
Birth_date DATE,
HireDate DATE,
Address VARCHAR(200),
City VARCHAR(100),
State VARCHAR(200),
Country VARCHAR(200),
PostelCode INT,
Fax VARCHAR(100),
Phone INT,
Email VARCHAR(200)
);

ALTER TABLE Employee ADD Levels VARCHAR(10);
DESCRIBE Employee;

-- 2.Customer Table
CREATE TABLE Customer(
customer_id INT AUTO_INCREMENT PRIMARY KEY,
first_name VARCHAR(80) NOT NULL,
last_name VARCHAR(80) NOT NULL,
company VARCHAR(160),
address VARCHAR(200),
city VARCHAR(100),
state VARCHAR(100),
country VARCHAR(100),
postal_code VARCHAR(20),
phone VARCHAR(40),
email VARCHAR(120) NOT NULL
);
DESCRIBE Customer;

-- 3.Invoice table
CREATE TABLE Invoice(
 invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    invoice_date DATE NOT NULL,
    billing_address VARCHAR(200),
    billing_city VARCHAR(100),
    billing_state VARCHAR(100),
    billing_country VARCHAR(100),
    billing_postal_code VARCHAR(20),
    total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);
DESCRIBE Invoice;

-- 8. Invoiceline table
CREATE TABLE InvoiceLine(
invoice_line_id INT AUTO_INCREMENT PRIMARY KEY,
invoice_id INT NOT NULL,
track_id INT NOT NULL,
unit_price DECIMAL(10,2) NOT NULL,
quantity INT NOT NULL,
FOREIGN KEY (invoice_id) REFERENCES invoice(invoice_id),
FOREIGN KEY (track_id) REFERENCES track(track_id)
);

-- 4.Artist table
CREATE TABLE IF NOT EXISTS artist (
    artist_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL
);

-- 5.Album table
CREATE TABLE  album (
    album_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    artist_id INT NOT NULL,
    FOREIGN KEY (artist_id) REFERENCES artist(artist_id)
);

-- 6.Genre Table

CREATE TABLE  genre (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL
);

-- 7.Track table

CREATE TABLE Track(
 track_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    album_id INT NOT NULL,
    genre_id INT NOT NULL,
    composer VARCHAR(220),
    milliseconds INT NOT NULL,
    bytes INT,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (album_id) REFERENCES album(album_id),
    FOREIGN KEY (genre_id) REFERENCES genre(genre_id)
);
-- 9.Playlist Table
CREATE TABLE PlayList(
PlaylistId int NOT NULL,
Name VARCHAR(100)
);

-- Easy Level Queries
-- 1. Find the most senior employee based on job title.
select EmployeeId,First_name,Last_name,title,Levels from Employee order by Levels DESC LIMIT 1;

-- 2.Determine which countries have the most invoices.
SELECT billing_country ,COUNT(*) AS Invoice_count from Invoice GROUP BY billing_country ORDER BY Invoice_count;

-- 3.Identify the top 3 invoice totals
 SELECT invoice_id,customer_id,invoice_date,Billing_address FROM Invoice ORDER BY total DESC LIMIT 3;
 
 -- 4.Find the city with the highest total invoice amount to determine the best location for a promotional event.
 SELECT billing_city,SUM(total) as high_total from Invoice GROUP BY billing_city ORDER BY high_total DESC LIMIT 1;
 
 -- 5.Identify the customer who has spent the most money.
SELECT c.customer_id, c.first_name,c.last_name, SUM(i.total) as total_spent 
from Customer as c JOIN Invoice as i ON C.Customer_id = i.customer_id 
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC LIMIT 1;

-- Moderate Level Queries:
-- 1. Find the email, first name, and last name of customers who listen to Rock music
SELECT DISTINCT c.email, c.first_name, c.last_name
FROM customer AS c
JOIN invoice AS i ON c.customer_id = i.customer_id
JOIN invoice_line AS il ON i.invoice_id = il.invoice_id
JOIN track AS t ON il.track_id = t.track_id
JOIN genre AS g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock';

-- 2. Identify the top 10 rock artists based on track count.
SELECT a.ArtistId,a.Name,COUNT(t.track_id) AS track_count 
FROM Artist AS a 
JOIN Album AS al ON a.ArtistId = al.ArtistId 
JOIN Track AS t ON al.AlbumlId= t.AlbumlId 
JOIN Genre AS g ON t.GenreId = g.GenreId
WHERE g.name = 'Rock'
GROUP BY a.artist_id, a.name
ORDER BY track_count DESC LIMIT 10;

-- 3. Find all track names that are longer than the average track length.
SELECT track_id, name, milliseconds
FROM track
WHERE milliseconds > (SELECT AVG(milliseconds) FROM track)
ORDER BY milliseconds DESC;
 
--  Advanced Level Queries:

-- 1.Calculate how much each customer has spent on each artist.
WITH customer_artist_revenue AS (
    SELECT c.customer_id, c.first_name, c.last_name,
           ar.artist_id, ar.name AS artist_name,
           il.unit_price * il.quantity AS line_amount
    FROM invoice_line AS il
    JOIN invoice AS i ON il.invoice_id = i.invoice_id
    JOIN customer AS c ON i.customer_id = c.customer_id
    JOIN track AS t ON il.track_id = t.track_id
    JOIN album AS al ON t.album_id = al.album_id
    JOIN artist AS ar ON al.artist_id = ar.artist_id
)
SELECT customer_id, first_name, last_name, artist_id, artist_name,
       SUM(line_amount) AS total_spent_on_artist
FROM customer_artist_revenue
GROUP BY customer_id, first_name, last_name, artist_id, artist_name
ORDER BY customer_id, total_spent_on_artist DESC;

-- 2. Determine the most popular music genre for each country based on purchases
WITH genre_country_counts AS (
    SELECT i.billing_country, g.genre_id, g.name AS genre_name,
           COUNT(*) AS purchase_count
    FROM invoice_line AS il
    JOIN invoice AS i ON il.invoice_id = i.invoice_id
    JOIN track AS t ON il.track_id = t.track_id
    JOIN genre AS g ON t.genre_id = g.genre_id
    GROUP BY i.billing_country, g.genre_id, g.name
),
genre_country_ranked AS (
    SELECT billing_country, genre_id, genre_name, purchase_count,
           RANK() OVER (PARTITION BY billing_country ORDER BY purchase_count DESC) AS genre_rank
    FROM genre_country_counts
)
SELECT billing_country, genre_id, genre_name, purchase_count
FROM genre_country_ranked WHERE genre_rank = 1 ORDER BY billing_country;

-- 3. Identify the top-spending customer for each country.
WITH country_customer_spend AS (
    SELECT i.billing_country, c.customer_id, c.first_name, c.last_name,
           SUM(i.total) AS total_spent
    FROM invoice AS i
    JOIN customer AS c ON i.customer_id = c.customer_id
    GROUP BY i.billing_country, c.customer_id, c.first_name, c.last_name
),
country_customer_ranked AS (
    SELECT billing_country, customer_id, first_name, last_name, total_spent,
           RANK() OVER (PARTITION BY billing_country ORDER BY total_spent DESC) AS spend_rank
    FROM country_customer_spend
)
SELECT billing_country, customer_id, first_name, last_name, total_spent
FROM country_customer_ranked WHERE spend_rank = 1 ORDER BY billing_country;

