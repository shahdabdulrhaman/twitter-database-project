# Twitter Database Simulation

A relational database project that simulates the core data of Twitter, built with MySQL.

## ER Diagram

![ER Diagram](er_diagram.png)

## Tables

| Table | Description |
|---|---|
| Users | Account data (username, email, encrypted password, creation date) |
| Profiles | Profile data (display name, bio) |
| Tweets | Tweet content and author |
| Follows | Who follows whom |
| Likes | Who liked which tweet |

## Relationships

- **Users to Profiles:** one-to-one
- **Users to Tweets:** one-to-many
- **Users to Users (Follows):** many-to-many
- **Users to Tweets (Likes):** many-to-many

## Features

- Auto-incrementing IDs for all primary keys
- Account creation date filled automatically
- Passwords encrypted with MD5 and stored as `BINARY(64)`
- Foreign keys enforce relationships between tables
- Stored procedure `createAccount`: adds a user and their profile in one call
- Stored procedure `User_Follow`: takes two usernames and adds the follow
- Query to count the tweets of a single user

## How to Run

1. Open MySQL Workbench
2. Open `twitter_db.sql`
3. Run the whole script

```sql
CALL createAccount('noura', 'noura@mail.com', 'pass789', 'Noura', 'I love coding');
CALL User_Follow('shahad', 'noura');
```

## Files

- `twitter_db.sql`: full database script
- `er_diagram.png`: ER diagram
