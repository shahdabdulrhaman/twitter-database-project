-- =====================================================
-- Project: Twitter Database Simulation
-- DBMS: MySQL
-- =====================================================


-- =====================================================
-- 1) Select the database
-- =====================================================

-- Replace twitter_db with the name of your own database
USE twitter_db;


-- =====================================================
-- 2) Create the tables
-- =====================================================

-- ---------- Users table ----------
-- Stores account information
CREATE TABLE Users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,         -- Serial number, filled automatically
  username VARCHAR(50) NOT NULL UNIQUE,           -- Username (must be unique)
  email VARCHAR(100) NOT NULL UNIQUE,             -- Email (must be unique)
  password BINARY(64) NOT NULL,                   -- Encrypted password
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP  -- Account creation date (current time by default)
);

-- ---------- Profiles table ----------
-- One-to-one relationship with Users
CREATE TABLE Profiles (
  profile_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,                    -- UNIQUE: each user has only one profile
  display_name VARCHAR(50),                       -- Display name
  bio VARCHAR(160),                               -- Short bio about the user
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
    ON DELETE CASCADE                             -- Deleting a user deletes their profile
);

-- ---------- Tweets table ----------
-- One-to-many relationship: one user can have many tweets
CREATE TABLE Tweets (
  tweet_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,                           -- Author of the tweet
  content VARCHAR(280) NOT NULL,                  -- Tweet content
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Time of the tweet
  FOREIGN KEY (user_id) REFERENCES Users(user_id)
    ON DELETE CASCADE
);

-- ---------- Follows table ----------
-- Many-to-many relationship between users (Users with itself)
CREATE TABLE Follows (
  follower_id INT NOT NULL,                       -- The user who follows
  following_id INT NOT NULL,                      -- The user being followed
  followed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (follower_id, following_id),        -- Prevents duplicate follows
  FOREIGN KEY (follower_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (following_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- ---------- Likes table ----------
-- Many-to-many relationship between users and tweets
CREATE TABLE Likes (
  user_id INT NOT NULL,                           -- The user who liked
  tweet_id INT NOT NULL,                          -- The liked tweet
  liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, tweet_id),                -- A user can like a tweet only once
  FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (tweet_id) REFERENCES Tweets(tweet_id) ON DELETE CASCADE
);


-- =====================================================
-- 3) Insert sample data
-- =====================================================

-- Users (passwords are encrypted with MD5)
INSERT INTO Users (username, email, password) VALUES
('shahad', 's@mail.com', MD5('123456')),
('sara', 'sara@mail.com', MD5('abc123'));

-- Profiles (user 1 = shahad, user 2 = sara)
INSERT INTO Profiles (user_id, display_name, bio) VALUES
(1, 'شهد', 'متخرجة علوم حاسب'),
(2, 'سارة', 'صباح الخير');

-- Tweets
INSERT INTO Tweets (user_id, content) VALUES
(1, 'هلا بالجميع'),
(1, 'أول تغريدة لي'),
(2, 'صباح الخير');

-- Follows: shahad follows sara, and sara follows shahad
INSERT INTO Follows (follower_id, following_id) VALUES
(1, 2),
(2, 1);

-- Likes: (who liked, which tweet)
INSERT INTO Likes (user_id, tweet_id) VALUES
(1, 3),
(2, 1),
(2, 2);


-- =====================================================
-- 4) Procedure: createAccount
-- Adds a user and their profile to both tables in one call
-- =====================================================
DELIMITER //

CREATE PROCEDURE createAccount(
  IN p_username VARCHAR(50),
  IN p_email VARCHAR(100),
  IN p_password VARCHAR(100),
  IN p_display_name VARCHAR(50),
  IN p_bio VARCHAR(160)
)
BEGIN
  -- Insert the user and encrypt the password
  INSERT INTO Users (username, email, password)
  VALUES (p_username, p_email, MD5(p_password));

  -- LAST_INSERT_ID() returns the id of the user just inserted,
  -- so we can link the new profile to that user
  INSERT INTO Profiles (user_id, display_name, bio)
  VALUES (LAST_INSERT_ID(), p_display_name, p_bio);
END //

DELIMITER ;


-- =====================================================
-- 5) Procedure: User_Follow
-- Takes the follower's username and the followed user's username,
-- looks up both ids, and adds the follow to the Follows table
-- =====================================================
DELIMITER //

CREATE PROCEDURE User_Follow(
  IN p_follower VARCHAR(50),
  IN p_following VARCHAR(50)
)
BEGIN
  -- Variables to hold the ids
  DECLARE v_follower_id INT;
  DECLARE v_following_id INT;

  -- Find each user's id from their username
  SELECT user_id INTO v_follower_id
  FROM Users WHERE username = p_follower;

  SELECT user_id INTO v_following_id
  FROM Users WHERE username = p_following;

  -- Add the follow to the Follows table
  INSERT INTO Follows (follower_id, following_id)
  VALUES (v_follower_id, v_following_id);
END //

DELIMITER ;


-- =====================================================
-- 6) Test the procedures
-- =====================================================

-- Create a new account (noura) with her profile
CALL createAccount('noura', 'noura@mail.com', 'pass789', 'نورة', 'أحب البرمجة');

-- shahad follows noura
CALL User_Follow('shahad', 'noura');


-- =====================================================
-- 7) Display the data
-- =====================================================
SELECT * FROM Users;
SELECT * FROM Profiles;
SELECT * FROM Tweets;
SELECT * FROM Follows;
SELECT * FROM Likes;


-- =====================================================
-- 8) Number of tweets for a single user (shahad)
-- =====================================================
SELECT u.username, COUNT(t.tweet_id) AS tweets_count
FROM Users u
LEFT JOIN Tweets t ON u.user_id = t.user_id   -- LEFT JOIN returns 0 if the user has no tweets
WHERE u.username = 'shahad'                   -- Restrict to a single user
GROUP BY u.username;