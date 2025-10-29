CREATE DATABASE NetflixDB;

USE NetflixDB;

CREATE TABLE NF_Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    user_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    registration_date DATE NOT NULL,
    plan ENUM('Basic', 'Standard', 'Premium') DEFAULT 'Basic'
);

CREATE TABLE Movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    genre VARCHAR(100) NOT NULL,
    release_year YEAR NOT NULL,
    rating DECIMAL(3, 1) NOT NULL
);

CREATE TABLE WatchHistory (
    watch_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    movie_id INT,
    watched_date DATE NOT NULL,
    completion_percentage INT CHECK (completion_percentage >= 0 AND completion_percentage <= 100),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id)
);

CREATE TABLE Reviews (
    review_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    user_id INT,
    review_text TEXT,
    rating DECIMAL(2, 1) CHECK (rating >= 0 AND rating <= 5),
    review_date DATE NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

SET SQL_SAFE_UPDATES=0;

SELECT * FROM Users;
SELECT * FROM Movies;
SELECT * FROM WatchHistory;
SELECT * FROM Reviews;


INSERT INTO NF_Users (user_name, email, registration_date, plan) 
VALUES
('John Doe', 'john.doe@example.com', '2024-01-10', 'Premium'),
('Jane Smith', 'jane.smith@example.com', '2024-01-15', 'Standard'),
('Alice Johnson', 'alice.johnson@example.com', '2024-02-01', 'Basic'),
('Bob Brown', 'bob.brown@example.com', '2024-02-20', 'Premium');

INSERT INTO Movies (title, genre, release_year, rating) 
VALUES
('Stranger Things', 'Drama', 2016, 8.7),
('Breaking Bad', 'Crime', 2008, 9.5),
('The Crown', 'History', 2016, 8.6),
('The Witcher', 'Fantasy', 2019, 8.2),
('Black Mirror', 'Sci-Fi', 2011, 8.8);

INSERT INTO WatchHistory (user_id, movie_id, watched_date, completion_percentage) 
VALUES
(1, 1, '2024-02-05', 100),
(2, 2, '2024-02-06', 80),
(3, 3, '2024-02-10', 50),
(4, 4, '2024-02-15', 100),
(1, 5, '2024-02-18', 90);

INSERT INTO Reviews (movie_id, user_id, review_text, rating, review_date) 
VALUES
(1, 1, 'Amazing storyline and great characters!', 4.5, '2024-02-07'),
(2, 2, 'Intense and thrilling!', 5.0, '2024-02-08'),
(3, 3, 'Good show, but slow at times.', 3.5, '2024-02-12'),
(4, 4, 'Fantastic visuals and acting.', 4.8, '2024-02-16');

-- 1. list of premium users
SELECT user_id,user_name,email
FROM NF_Users
WHERE plan='Premium';

-- 2.Mvies in Drama Genre with rating higher than 8.5
Select movie_id,title,genre
FROM Movies
WHERE genre='Drama' and rating>=8.5;

-- 3. average rating of all movies released after 2015
SELECT * FROM Movies;
SELECT AVG(rating) as average_rating
FROM Movies
WHERE release_year>2015;

-- 4. List the names of users who have watched the movie Stranger Things along with their completion percentage
SELECT * FROM WatchHistory;
SELECT * FROM Movies;
SELECT * FROM NF_Users ;
SELECT U.user_id,U.user_name,WH.completion_percentage
FROM NF_Users U
JOIN WatchHistory WH ON WH.user_id=U.user_id
JOIN Movies m ON m.movie_id=wh.movie_id
WHERE m.title='Stranger Things';

-- 5. Find the name of the user(s) who rated a movie the highest among all reviews:
SELECT u.user_name
FROM NF_Users u
JOIN Reviews r on r.user_id=u.user_id
WHERE r.rating=(SELECT MAX(rating) FROM Reviews);

-- 6. Calculate the number of movies watched by each user and sort by the highest count:
SELECT u.user_name,
COUNT(wh.movie_id) as counts
FROM NF_Users u 
JOIN WatchHistory wh ON wh.user_id=u.user_id
GROUP BY u.user_id
ORDER BY counts DESC;

-- 7.List all movies watched by John Doe, including their genre, rating, and his completion percentage:
SELECT * FROM NF_Users;

SELECT u.user_id,u.user_name,m.title,m.rating,wh.completion_percentage
FROM NF_Users u
JOIN WatchHistory wh ON wh.user_id=u.user_id
JOIN Movies m ON m.movie_id=wh.movie_id
WHERE u.user_name='John Doe';

SET SQL_SAFE_UPDATES=0;

-- 8.Update the movie's rating for Stranger Things:
UPDATE Movies
SET rating=8.9
WHERE title='Stranger Things';
SELECT * FROM Movies;

-- 9.Remove all reviews for movies with a rating below 4.0:
SELECT * FROM Reviews;
DELETE FROM  Reviews
WHERE rating<='4';

-- 10. Fetch all users who have reviewed a movie but have not watched it completely (completion percentage < 100):
SELECT u.user_name,wh.movie_id,m.title,wh.completion_percentage
FROM Users u 
JOIN WatchHistory wh on wh.user_id=u.user_id and wh.movie_id
JOIN Movies m on m.movie_id=wh.movie_id
WHERE wh.completion_percentage<100 OR completion_percentage IS NULL ;

-- 11. List all movies watched by John Doe along with their genre and his completion percentage:
SELECT u.user_name,m.title,m.genre,wh.completion_percentage 
FROM WatchHistory wh 
JOIN Movies m on m.movie_id=wh.movie_id
JOIN NF_Users u ON u.user_id=wh.user_id
WHERE u.user_name='John Doe';

-- 12.Retrieve all users who have reviewed the movie Stranger Things, including their review text and rating:
SELECT u.user_name,m.title,r.review_text,r.rating
FROM NF_Users u
JOIN Reviews r on r.user_id=u.user_id
JOIN Movies m on m.movie_id=r.movie_id
WHERE m.title='Stranger Things';

-- 13. Fetch the watch history of all users, including their name, email, movie title, genre, watched date, and completion percentage:
SELECT  u.user_name, u.email,m.title, m.genre,
wh.watched_date,wh.completion_percentage
FROM NF_Users u 
JOIN WatchHistory wh on wh.user_id=u.user_id
JOIN Movies m on m.movie_id=wh.movie_id;

-- 14.List all movies along with the total number of reviews and average rating for each movie, including only movies with at least two reviews:
SELECT m.movie_id,m.title,
AVG(r.rating) as avg_rating,
COUNT(r.rating) as rating_count
FROM Movies m 
JOIN Reviews r on r.movie_id=m.movie_id
GROUP BY m.movie_id
-- HAVING COUNT(r.rating)>=2;

