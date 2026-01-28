use ss13;
CREATE TABLE likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_like (post_id, user_id)
);

ALTER TABLE posts ADD COLUMN likes_count INT DEFAULT 0;

DELIMITER $$
create procedure insert_like(in posts_id_table_likes int, in user_id_likes int)
begin
	begin
    rollback;
    end;
    start transaction;
insert into likes(post_id,user_id)
values(posts_id_table_likes,user_id_likes);

update posts
set likes_count = likes_count +1
where post_id = posts_id_table_likes;
    COMMIT;
end $$
DELIMITER ;

CALL insert_like(5, 1);


