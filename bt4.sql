use ss13;


CREATE TABLE IF NOT EXISTS comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

ALTER TABLE posts ADD COLUMN comments_count INT DEFAULT 0;

DELIMITER $$

CREATE PROCEDURE sp_post_comment(
    IN p_post_id INT,
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Nếu có lỗi SQL bất ngờ, rollback toàn bộ
        ROLLBACK;
    END;

    START TRANSACTION;

    -- Bước 1: INSERT vào comments
    INSERT INTO comments(post_id, user_id, content)
    VALUES (p_post_id, p_user_id, p_content);

    -- Tạo savepoint sau khi insert
    SAVEPOINT after_insert;

    -- Bước 2: UPDATE tăng comments_count
    UPDATE posts
    SET comments_count = comments_count + 1
    WHERE post_id = p_post_id;

    -- Nếu update không ảnh hưởng dòng nào (post_id không tồn tại), rollback về savepoint
    IF ROW_COUNT() = 0 THEN
        ROLLBACK TO after_insert;
        ROLLBACK; -- rollback toàn bộ transaction
    ELSE
        COMMIT;
    END IF;
END $$

DELIMITER ;

CALL sp_post_comment(2, 1, 'Bình luận thành công');

CALL sp_post_comment(999, 1, 'Bình luận lỗi test');