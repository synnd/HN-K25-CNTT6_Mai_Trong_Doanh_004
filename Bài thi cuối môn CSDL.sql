create database library_manager;
use library_manager;

-- Bảng 1: Readers
create table Readers(
	reader_id int auto_increment primary key,
    full_name varchar(100) not null,
    email varchar(100)  not null unique,
    phone_number varchar(15) not null unique,
	created_at datetime default current_timestamp
);
-- Bảng 2: Membership_Details

create table Membership_Details(
	card_id varchar(10) primary key,
    reader_id int not null,
    card_rank enum('Standard', 'VIP'),
    expiry_date date not null,
    citizen_id varchar(50) not null unique,
    foreign key(reader_id) references Readers(reader_id)
);

-- Bảng 3: Categories
 create table Categories (
	category_id int auto_increment primary key,
    category_name varchar(100) not null unique,
    description varchar(255) not null
 );
 
 -- Bảng Sách (Books)
create table books(
	book_id int auto_increment primary key,
    title varchar(100) not null unique,
    author varchar(100) not null,
    category_id int not null,
    price decimal(10,2) check(price>0),
    stock_quantity int check(stock_quantity >= 0),
    foreign key(category_id) references Categories(category_id)
);

-- Bảng 5: Loan_Records
create table  Loan_Records(
	loan_id int auto_increment primary key,
    reader_id int not null,
    book_id int not null,
    borrow_date date, 
    due_date date ,
    return_date date,
    constraint check_date check(borrow_date < due_date),
	foreign key(book_id) references books(book_id),
    foreign key(reader_id) references Readers(reader_id)
);

-- Viết Script chèn dữ liệu Bảng Độc giả (Readers)
insert into Readers(reader_id, full_name, email, phone_number, created_at) values
(1,'Nguyen Van A','anv@gmail.com','901234567','2022/1/15'),
(2,'Tran Thi B','btt@gmail.com','912345678','2022/5/20'),
(3,'Le Van C','cle@yahoo.com','922334455','2023/2/10'),
(4,'Pham Minh D','dpham@hotmail.com','933445566','2023/11/5'),
(5,'Hoang Anh E','ehoang@gmail.com','944556677','2023/1/12');


-- Bảng Chi tiết thẻ thành viên 
insert into membership_details(card_id, reader_id, card_rank, expiry_date, citizen_id) values
('CARD-001',1,'Standard','2025/1/15','123456789'),
('CARD-002',2,'VIP','2025/5/20','234567890'),
('CARD-003',3,'Standard','2024/2/10','345678901'),
('CARD-004',4,'VIP','2025/11/5','456789012'),
('CARD-005',5,'Standard','2026/1/12','567890123');

-- Bảng Danh mục sách (Categories)
insert into categories(category_id, category_name, description) values
(1,'IT','Sách về công nghệ thông tin và lập trình'),
(2,'Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
(3,'Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
(4,'Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
(5,'Lich Su','Sách nghiên cứu lịch sử, văn hóa');

insert into books(book_id, title, author, category_id, price, stock_quantity) values
(1,'Clean Code','Robert C. Martin',1,450000,10),
(2,'Dac Nhan Tam','Dale Carnegie',2,150000,50),
(3,'Harry Potter 1','J.K. Rowling',3,250000,5),
(4,'IELTS Reading','Cambridge',4,180000,0),
(5,'Dai Viet Su Ky','Le Van Huu',5,300000,20);

insert into loan_records(loan_id, reader_id, book_id, borrow_date, due_date,return_date) values
(101, 1, 1, '2023/11/15','2023/11/22' ,'2023/11/20' ),
(102, 2, 2, '2023/12/1','2023/12/8' ,'2023/12/5' ),
(103, 1, 3, '2024/1/10','2024/1/17' ,null ),
(104, 3, 4, '2023/5/20','2023/5/27' ,null),
(105, 4, 1, '2023/1/18','2024/1/25' ,null );

-- 2 Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách
--  thuộc danh mục 'Van Hoc' mà chưa được trả
set sql_safe_updates =0 ;
update loan_records
set  due_date = day(due_date) + 7
where  return_date is null and 
		book_id = (select book_id from books b 
					join categories c on c.category_id = b.category_id
                    where category_name = 'Van Hoc');

-- 3 Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách (return_date KHÔNG NULL)
--  và có ngày mượn trước tháng 10/2023.
delete from loan_records
where  return_date is not null and borrow_date < '2023-10-01';

-- Phan 2 
-- 1 Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price)
--  thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ
select book_id, title, price
from books b
join categories c on c.category_id =  b.category_id
where category_name = 'IT' and price > 200000;

-- Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) 
-- đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email
from readers
where year(created_at) = 2022 and email like ('%@gmail.com');

-- Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất,
--  sắp xếp theo thứ tự giảm dần.  
-- bỏ qua 2 cuốn sách đắt nhất đầu tiên
select book_id, title,author,price
from books
order by price desc
limit 5 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO 

-- Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gồm:
--  Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. 
-- Chỉ hiển thị các đơn mượn chưa trả sách.
select l.loan_id ,r.full_name , b.title, l.borrow_date, l.due_date
from  loan_records l
join readers r on r.reader_id = l.reader_id
join books b on b.book_id= l.book_id
where return_date is null;

-- Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). 
-- Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select c.category_name, stock_quantity
from categories c 
join books b on b.category_id =c.category_id
where stock_quantity > 10;

-- Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP'
--  nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
select full_name
from readers r
join membership_details m on  m.reader_id = r.reader_id
join loan_records l on l.reader_id = r.reader_id
join books b on b.book_id = l.book_id
where m.card_rank = 'VIP' and b.price < 300000;

-- PHẦN 4: INDEX VÀ VIEW

-- 1 Tạo một Composite Index trên bảng Loan_Records 
create index idx_loan_dates on Loan_Records (borrow_date,return_date);

-- 2 Tạo một View 
create view vw_overdue_loans as
select l.loan_id ,r.full_name , b.title, l.borrow_date, l.due_date
from  loan_records l
join readers r on r.reader_id = l.reader_id
join books b on b.book_id= l.book_id
where curdate() > l.due_date;

-- Them  người có ngày trả lớn hơn hiện tại
insert into loan_records(loan_id, reader_id, book_id, borrow_date, due_date,return_date) values
(106, 1, 5, '2024-04-22','2026-08-08' ,null);
select *from vw_overdue_loans;
-- PHẦN 5: TRIGGER (15 ĐIỂM)

-- 1.  Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho
delimiter //
create trigger trg_after_loan_insert
after insert on Loan_Records 
for each row
begin 
	update books
    set stock_quantity = stock_quantity - 1
    where book_id = new.book_id;
end //
delimiter ;
-- Test trigger
insert into loan_records(loan_id, reader_id, book_id, borrow_date, due_date,return_date) values
(107, 1, 1, '2024/1/15','2025/1/15' ,'2026/1/15');

-- 2  Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn
--  (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL)

delimiter //
create trigger trg_prevent_delete_active_reader 
before delete on Readers  
for each row
begin
	if exists (
		SELECT 1	
        from  loan_records l
        join  Readers r on r.reader_id = l.reader_id
        where return_date is NULL and l.reader_id = old.reader_id
    ) then 
		signal sqlstate '45000' set message_text ='Không thể xóa người dùng chưa trả sách!!!';
	end if;
end //
delimiter ;
-- test trigger
delete from Readers 
where reader_id = 1;

-- PHẦN 6: STORED PROCEDURE

-- Câu 1 (7đ): Viết Procedure sp_check_availability

delimiter //
create procedure sp_check_availability(
	in p_book_id int ,
    out p_message varchar(100)
)
begin
	declare v_quantity int ;
    
    select stock_quantity into v_quantity
    from books
    where book_id = p_book_id;
    
    if v_quantity = 0 then 
		set p_message= 'Hết hàng';
	elseif  v_quantity <= 5 then 
		set p_message= 'Sắp hết';
    else 
		set p_message= 'Còn hàng';
	end if;
end //
delimiter ;
-- 'Hết hàng' nếu tồn kho = 0.
call sp_check_availability(4,@msg);
select @msg;
-- 'Sắp hết' nếu 0 < tồn kho <= 5.
call sp_check_availability(3,@msg);
select @msg;
-- 'Còn hàng' nếu tồn kho > 5.
call sp_check_availability(1,@msg);
select @msg;


-- Câu 2 (8đ): Viết Procedure sp_return_book_transaction để xử lý trả sách an toàn với Transaction:
delimiter //
create procedure  sp_return_book_transaction(
	in p_loan_id int ,
    out p_message varchar(100)
)
begin
	declare v_return_date date ;
    declare v_book_id int ;
    start transaction;
    
    --  Kiểm tra xem phiếu mượn này đã được trả chưa, Lấy ID sách 
    select return_date, book_id into v_return_date , v_book_id
    from loan_records 
    where loan_id = p_loan_id;
    
    if v_return_date is not null then 
		signal sqlstate '45000' set message_text ='Sách đã trả rồi';
        rollback;
	end if;
    
    -- Cập nhật ngày trả
    update loan_records
    set return_date = due_date
    where loan_id = p_loan_id;
    
    -- Cộng lại số lượng tồn kho (stock_quantity) lên 1 
    update books
    set stock_quantity = stock_quantity+1
    where book_id = v_book_id;
		
    commit;
    set p_message = 'Cập nhật thành công phiếu trả!!!';
end //
delimiter ; 
-- Trường hợp  :  Đã trả sách
call sp_return_book_transaction(101,@msg);
select @msg;
-- Trường hợp : Chưa trả 
call sp_return_book_transaction(103,@msg);
select @msg;


