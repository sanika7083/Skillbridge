-- Run inside a NEW database named skillbridge_v2 (your old database stays untouched)
CREATE TABLE users(id SERIAL PRIMARY KEY, full_name VARCHAR(100) NOT NULL, email VARCHAR(150) NOT NULL, mobile VARCHAR(15) NOT NULL,
 college VARCHAR(150) NOT NULL, password_hash TEXT NOT NULL, role VARCHAR(10) NOT NULL DEFAULT 'STUDENT' CHECK(role IN('STUDENT','ADMIN')),
 active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMP NOT NULL DEFAULT now());
CREATE UNIQUE INDEX users_email_uq ON users(lower(email));
CREATE TABLE user_profiles(user_id INT PRIMARY KEY REFERENCES users ON DELETE CASCADE, course VARCHAR(80), academic_year VARCHAR(30), about VARCHAR(500),
 photo TEXT, interests TEXT, experience TEXT, availability TEXT);
CREATE TABLE skills(id SERIAL PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(50) NOT NULL DEFAULT 'Other');
CREATE TABLE user_skills(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users ON DELETE CASCADE, skill_id INT NOT NULL REFERENCES skills,
 type VARCHAR(5) NOT NULL CHECK(type IN('TEACH','LEARN')), level VARCHAR(12) NOT NULL DEFAULT 'BEGINNER', description VARCHAR(500), UNIQUE(user_id,skill_id,type));
CREATE TABLE learning_requests(id SERIAL PRIMARY KEY, requester_id INT NOT NULL REFERENCES users, receiver_id INT NOT NULL REFERENCES users,
 user_skill_id INT NOT NULL REFERENCES user_skills, status VARCHAR(10) NOT NULL DEFAULT 'PENDING', created_at TIMESTAMP DEFAULT now(), CHECK(requester_id<>receiver_id));
CREATE UNIQUE INDEX one_open_request ON learning_requests(requester_id,user_skill_id) WHERE status IN('PENDING','ACCEPTED');
CREATE TABLE sessions(id SERIAL PRIMARY KEY, request_id INT NOT NULL REFERENCES learning_requests, starts_at TIMESTAMP NOT NULL,
 minutes INT NOT NULL CHECK(minutes BETWEEN 15 AND 240), status VARCHAR(10) NOT NULL DEFAULT 'SCHEDULED', meeting_link TEXT,
 teacher_confirmed BOOLEAN DEFAULT FALSE, learner_confirmed BOOLEAN DEFAULT FALSE);
CREATE UNIQUE INDEX one_open_session ON sessions(request_id) WHERE status='SCHEDULED';
CREATE TABLE reviews(id SERIAL PRIMARY KEY, session_id INT NOT NULL REFERENCES sessions, reviewer_id INT NOT NULL REFERENCES users,
 rating INT NOT NULL CHECK(rating BETWEEN 1 AND 5), comment VARCHAR(500), UNIQUE(session_id,reviewer_id));
CREATE TABLE wallets(user_id INT PRIMARY KEY REFERENCES users ON DELETE CASCADE, balance INT NOT NULL DEFAULT 0 CHECK(balance>=0));
CREATE TABLE transactions(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users, amount INT NOT NULL, description VARCHAR(200),
 session_id INT REFERENCES sessions, created_at TIMESTAMP DEFAULT now(), UNIQUE(user_id,session_id));
CREATE TABLE posts(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users, category VARCHAR(30), content VARCHAR(2000) NOT NULL, created_at TIMESTAMP DEFAULT now());
CREATE TABLE comments(id SERIAL PRIMARY KEY, post_id INT NOT NULL REFERENCES posts ON DELETE CASCADE, user_id INT NOT NULL REFERENCES users,
 parent_id INT REFERENCES comments ON DELETE CASCADE, content VARCHAR(1000) NOT NULL, created_at TIMESTAMP DEFAULT now());
CREATE TABLE likes(post_id INT REFERENCES posts ON DELETE CASCADE, user_id INT REFERENCES users, PRIMARY KEY(post_id,user_id));
CREATE TABLE notifications(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users ON DELETE CASCADE, message VARCHAR(300) NOT NULL, link TEXT, is_read BOOLEAN DEFAULT FALSE, created_at TIMESTAMP DEFAULT now());
CREATE TABLE resources(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users, skill_id INT REFERENCES skills, title VARCHAR(150) NOT NULL, url TEXT NOT NULL, category VARCHAR(50));
CREATE TABLE bookmarks(user_id INT REFERENCES users, resource_id INT REFERENCES resources ON DELETE CASCADE, PRIMARY KEY(user_id,resource_id));
CREATE TABLE saved_partners(user_id INT REFERENCES users, partner_id INT REFERENCES users, PRIMARY KEY(user_id,partner_id));
CREATE TABLE badges(id SERIAL PRIMARY KEY, name VARCHAR(80) UNIQUE NOT NULL, rule VARCHAR(40) NOT NULL, target INT NOT NULL);
CREATE TABLE user_badges(user_id INT REFERENCES users, badge_id INT REFERENCES badges, earned_at TIMESTAMP DEFAULT now(), PRIMARY KEY(user_id,badge_id));
CREATE TABLE reports(id SERIAL PRIMARY KEY, user_id INT NOT NULL REFERENCES users, kind VARCHAR(10) NOT NULL CHECK(kind IN('REPORT','SUPPORT')), message VARCHAR(1000) NOT NULL, status VARCHAR(10) DEFAULT 'OPEN');
