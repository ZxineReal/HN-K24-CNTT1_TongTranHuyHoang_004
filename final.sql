create database final_sql_004;
use final_sql_004;

create table Readers(
	reader_id int auto_increment primary key,
    full_name varchar(255) not null,
    email varchar(255) not null unique,
    phone_number varchar(20) not null,
	created_at date default (current_date())
);

create table Membership_Details(
	card_number varchar(20) primary key,
    reader_id int not null unique,
	member_rank varchar(20) not null,
    expiry_date date,
    citizen_id varchar(20) not null unique,
    
    foreign key (reader_id) references Readers(reader_id)
);

create table Categories(
	category_id int auto_increment primary key,
    category_name varchar(20),
    description text
);

create table Books(
	book_id int auto_increment primary key,
    title varchar(255) not null,
    author varchar(255) not null,
    category_id int not null,
    price int check (price > 0),
    stock_quantity int check (stock_quantity >= 0),
    
    foreign key (category_id) references Categories(category_id)
);

create table Loan_Records(
	loan_id int auto_increment primary key,
    reader_id int not null,
    book_id int not null, 
    borrow_date date not null,
    due_date date not null,
    return_date date,
    
    foreign key (reader_id) references Readers (reader_id),
    foreign key (book_id) references Books (book_id)
);
-- Không thể thêm ràng buộc Ngày dự kiến trả phải sau Ngày mượn vì sql không cho phép tham chiếu trực tiếp trong cột khác

--   - Viết script INSERT để chèn dữ liệu mẫu vào 5 bảng (Sử dụng dữ liệu mẫu ở trên 
-- hoặc tự thêm sao cho đủ tối thiểu 5 bản ghi mỗi bảng).
insert into Readers(reader_id, full_name, email, phone_number, created_at) values 
(1,	'Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
(2,	'Tran Thi B', 'btt@gmail.com', '912345678', '2022-05-20'),
(3,	'Le Van C',	'cle@yahoo.com', '922334455', '2023-10-02'),
(4,	'Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-05-11'),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', '2024-12-01');

insert into Membership_Details(card_number,	reader_id, member_rank,	expiry_date, citizen_id) values
('CARD-001', 1,	'Standard',	'2025-01-15', '123456789'),
('CARD-002', 2,	'VIP',	'2025-05-20', '234567890'),
('CARD-003', 3,	'Standard',	'2024-10-02', '345678901'),
('CARD-004', 4,	'VIP',	'2025-05-11', '456789012'),
('CARD-005', 5,	'Standard',	'2025-12-01', '567890123');

insert into Categories(category_id,	category_name, description) values
(1,	'IT', 'Sách về công nghệ thông tin và lập trình'),
(2,	'Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
(3,	'Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ'),
(4,	'Ngoai Ngu', 'Sách học tiếng Anh, Nhật, Hàn'),
(5,	'Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');

insert into Books(book_id, title, author, category_id, price, stock_quantity) values
(1,	'Clean Code', 'Robert C. Martin', 1, 450000, 10),
(2,	'Dac Nhan Tam',	'Dale Carnegie', 2, 150000, 50),
(3,	'Harry Potter 1', 'J.K. Rowling', 3, 250000, 5),
(4,	'IELTS Reading', 'Cambridge', 4, 180000, 0),
(5, 'Dai Viet Su Ky', 'Le Van Huu', 5, 300000, 20);

insert into Loan_Records(loan_id, reader_id, book_id, borrow_date, due_date, return_date) values
(101, 1, 1,	'2023-11-15', '2023-11-22',	'2023-11-20'),
(102, 2, 2,	'2023-12-01', '2023-08-12',	'2023-12-05'),
(103, 1, 3,	'2024-01-10', '2024-01-17',	null),
(104, 3, 4,	'2023-05-20', '2023-05-27',	null),
(105, 4, 1,	'2024-01-18', '2024-01-25',	null);

--  - Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách 
-- thuộc danh mục 'Van Hoc' mà chưa được trả (return_date IS NULL).
update Loan_Records set due_date = due_date + 7 
where book_id in
(select book_id from Books where category_id in 
(select category_id from Categories where category_name = 'Van Hoc'));

--   - Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách 
-- (return_date KHÔNG NULL) và có ngày mượn trước tháng 10/2023.
delete from Loan_Records 
where return_date is not null and (year(borrow_date) <= 2023 and month(borrow_date) <= 10);

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- - Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) 
-- thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
select book_id, title, price from Books 
where category_id in (select category_id from Categories where category_name = 'IT')
and price > 200000;

-- - Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022
--  và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email from Readers 
where year(created_at) = 2022 and email like '%@gmail.com';

-- - Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. 
-- Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
select * from Books 
order by price desc
limit 5 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- - Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gômg: 
-- Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.
select ld.loan_id, r.full_name, b.title, ld.borrow_date, ld.return_date from Loan_Records ld 
join Readers r on ld.reader_id = r.reader_id
join Books b on ld.book_id = b.book_id;

-- - Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). 
-- Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select c.category_id, c.category_name, c.description, 
(select sum(stock_quantity) from Books where category_id = c.category_id) as stock_quantity
from Categories c;

-- - Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' 
-- nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
select full_name from Readers where
reader_id in
(select reader_id from Membership_Details
where member_rank = 'Vip' and reader_id in
(select reader_id from Loan_Records where book_id in
(select book_id from Books where price <= 300000)));

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: 
-- borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn
create index idx_loan_dates on Loan_Records(borrow_date, return_date);

-- - Câu 2 (5đ): Tạo một View tên là vw_overdue_loans hiển thị:
-- Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. 
-- View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
create view vw_overdue_loans as
select ld.loan_id, r.full_name, ld.borrow_date, ld.due_date from Loan_Records ld
join Readers r on ld.reader_id = r.reader_id
where ld.return_date > ld.due_date;

-- PHẦN 5: TRIGGER
-- Câu 1 (5đ): Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, 
-- hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị
delimiter //

create trigger trg_after_loan_insert
after insert on Loan_Records
for each row
	
begin
	update Books set stock_quantity = stock_quantity - 1 where book_id = new.book_id;
end //

delimiter ;

-- - Câu 2 (5đ): Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers
-- nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). 
-- Gợi ý: Sử dụng SIGNAL SQLSTATE.
delimiter //

create trigger trg_prevent_delete_active_reader
before delete on Readers
for each row
	
begin
	if old.reader_id in (select reader_id from Loan_Records where return_date is null)
		then signal sqlstate '45000'
		set message_text = 'Độc giả vẫn đang mượn sách';
		end if;
end //

delimiter ;

-- PHẦN 6: STORED PROCEDURE
-- - Câu 1 (10đ): Viết Procedure sp_check_availability nhận vào Mã sách (p_book_id). 
-- Procedure trả về thông báo qua tham số OUT p_message:
-- 'Hết hàng' nếu tồn kho = 0.
-- 'Sắp hết' nếu 0 < tồn kho <= 5.
-- 'Còn hàng' nếu tồn kho > 5.
delimiter //

create procedure sp_check_availability(
	p_book_id int,
    out p_message text
)

begin
	declare p_stock_quantity int;
    select stock_quantity into p_stock_quantity 
    from Books where book_id = p_book_id;
    
    if p_stock_quantity = 0 then
    set p_message = 'Hết hàng';
    elseif p_stock_quantity > 0 and p_stock_quantity <= 5 then
    set p_message = 'Sắp hết';
    else set p_message = 'Còn hàng';
	end if;
end //

delimiter ;

-- - Câu 2 (10đ): Viết Procedure sp_return_book_transaction để xử lý trả sách an toàn với Transaction:
-- Input: p_loan_id.
-- B1: Bắt đầu giao dịch (START TRANSACTION).
-- B2: Kiểm tra xem phiếu mượn này đã được trả chưa. Nếu return_date không NULL, Rollback và báo lỗi "Sách đã trả rồi".
-- B3: Cập nhật ngày trả (return_date) là ngày hiện tại trong bảng Loan_Records.
-- B4: Cộng lại số lượng tồn kho (stock_quantity) lên 1 trong bảng Books (dựa vào book_id lấy từ phiếu mượn).
-- B5: COMMIT nếu thành công. ROLLBACK nếu có lỗi xảy ra.
delimiter //

create procedure sp_return_book_transaction(
	p_loan_id int
)

begin
    declare p_book_id int default 0;
    
    start transaction;
    
	select loan_id into p_book_id from Loan_Records where loan_id = p_loan_id and return_date is null;
    
    if p_book_id = 0 or p_book_id is null then
    signal sqlstate '45000' 
    set message_text = 'Sách đã trả rồi';
    rollback;
    end if;
    
    update Loan_Records set return_date = current_date() where loan_id = p_loan_id;
    update Books set stock_quantity = stock_quantity + 1 where book_id = p_book_id;
    
    commit;
end //

delimiter ;