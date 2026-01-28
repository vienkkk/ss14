use ss13;
CREATE TABLE follows (
    follower_id INT NOT NULL,
    followed_id INT NOT NULL,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY (follower_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (followed_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Thêm cột following_count và followers_count vào bảng users
ALTER TABLE users
ADD COLUMN following_count INT DEFAULT 0,
ADD COLUMN followers_count INT DEFAULT 0;

-- Bảng quan hệ follow
CREATE TABLE IF NOT EXISTS followers (
    follower_id INT NOT NULL,
    followed_id INT NOT NULL,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY (follower_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (followed_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Bảng log lỗi khi follow thất bại
CREATE TABLE IF NOT EXISTS follow_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    follower_id INT,
    followed_id INT,
    error_message VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


DELIMITER $$

CREATE PROCEDURE sp_follow_user(
    IN p_follower_id INT,
    IN p_followed_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    sp_block: BEGIN
        START TRANSACTION;

        -- Kiểm tra không tự follow chính mình
        IF p_follower_id = p_followed_id THEN
            INSERT INTO follow_log(follower_id, followed_id, error_message)
            VALUES (p_follower_id, p_followed_id, 'User cannot follow themselves');
            ROLLBACK;
            LEAVE sp_block;
        END IF;

        -- Kiểm tra cả hai user có tồn tại
        IF (NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_follower_id))
           OR (NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_followed_id)) THEN
            INSERT INTO follow_log(follower_id, followed_id, error_message)
            VALUES (p_follower_id, p_followed_id, 'One or both users do not exist');
            ROLLBACK;
            LEAVE sp_block;
        END IF;

        -- Kiểm tra chưa follow trước đó
        IF EXISTS (SELECT 1 FROM followers 
                   WHERE follower_id = p_follower_id 
                     AND followed_id = p_followed_id) THEN
            INSERT INTO follow_log(follower_id, followed_id, error_message)
            VALUES (p_follower_id, p_followed_id, 'Already following');
            ROLLBACK;
            LEAVE sp_block;
        END IF;

        -- Nếu mọi kiểm tra OK: INSERT và UPDATE
        INSERT INTO followers(follower_id, followed_id)
        VALUES (p_follower_id, p_followed_id);

        UPDATE users
        SET following_count = following_count + 1
        WHERE user_id = p_follower_id;

        UPDATE users
        SET followers_count = followers_count + 1
        WHERE user_id = p_followed_id;

        COMMIT;
    END sp_block;
END $$

DELIMITER ;

CALL sp_follow_user(1, 2);

CALL sp_follow_user(1, 1);

CALL sp_follow_user(999, 2);