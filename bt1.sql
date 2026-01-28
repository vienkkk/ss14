create database ss13;

use ss13;

-- Tạo bảng users
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0
);

-- Tạo bảng posts
CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

DELIMITER $$
create procedure insert_posts(in insert_for_user_id int,in insert_content text)
begin
	begin
    start transaction;
    end;
 INSERT INTO posts (user_id, content)
    VALUES (insert_for_user_id, insert_content);

    -- 2. Tăng posts_count cho user
    UPDATE users
    SET posts_count = posts_count + 1
    WHERE user_id = insert_for_user_id;

    -- 3. Nếu không lỗi thì commit
    COMMIT;
end $$
DELIMITER ;

INSERT INTO users (username, posts_count)
VALUES ('son', 0);

CALL insert_posts(1, 'Hello');
CALL insert_posts(999, 'Bài viết thử nghiệm gây lỗi');