/*
	BE101 - Nhập môn CSDL với PostgreSQL
	JBIOC62 - Vũ Đức Mạnh
	Lớp JB-IOC-PTHB251229
*/
-- C1/// Tạo bảng theo cấu trúc
create table customer(
	customer_id varchar(5) primary key not null,
	customer_full_name varchar(100) not null,
	customer_email varchar(100) not null unique,
	customer_phone varchar(15) not null,
	customer_address varchar(255) not null
);
create table room(
	room_id varchar(5) primary key not null,
	room_type varchar(50) not null,
	room_price decimal(10, 2) not null,
	room_status varchar(20) not null,
	room_area decimal(5,2) not null
);
create table booking(
	booking_id int primary key generated always as identity not null, --tương đương serial
	customer_id varchar(5) not null references Customer(customer_id),
	room_id varchar(5) not null references room(room_id),
	check_in_date date not null,
	check_out_date date not null,
	total_amount decimal(10, 2)
);

create table payment(
	payment_id int primary key generated always as identity not null,
	booking_id int not null references booking(booking_id),
	payment_method varchar(50) not null,
	payment_date date not null,
	payment_amount decimal(10, 2) not null
);

-- C2/// Insert data
insert into customer(customer_id,customer_full_name,customer_email,customer_phone,customer_address) values
('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

insert into room(room_id,room_type,room_price,room_status,room_area) values
('R001','Single',100.0,'Available',25),
('R002','Double',150.0,'Booked',40),
('R003','Suite',250.0,'Available',60),
('R004','Single',120.0,'Booked',30),
('R005','Double',160.0,'Available',35);

insert into booking(customer_id,room_id,check_in_date,check_out_date,total_amount) values
('C001','R001','2025-03-01','2025-03-05',400.0),
('C002','R002','2025-03-02','2025-03-06',600.0),
('C003','R003','2025-03-03','2025-03-07',1000.0),
('C004','R004','2025-03-04','2025-03-08',480.0),
('C005','R005','2025-03-05','2025-03-09',800.0);
select * from booking; -- checks data

insert into payment(booking_id,payment_method,payment_date,payment_amount) values
(1,'Cash','2025-03-05',400.0),
(2,'Credit Card','2025-03-06',600.0),
(3,'Bank Transfer','2025-03-07',1000.0),
(4,'Cash','2025-03-08',480.0),
(5,'Credit Card','2025-03-09',800.0);
select * from payment; -- checks data

--C3/// Cập nhật dữ liệu
/*failed code:
update Booking
set total_amount = (check_in_date-check_out_date) * (select room_price from room r where r.room_id = room_id limit 1) -- formula: ((cki_date-cko_date)*room_price)
where room_status='Booked'
	and check_in_date < current_date;
*/

--C4/// Xóa dữ liệu
delete from payment where payment_method='Cash' and payment_amount<500

--S2/// Truy vấn dữ liệu
	-- C5
select
	customer_id,
	customer_full_name,
	customer_email,
	customer_phone,
	customer_address
from customer
order by customer_full_name asc;
	--C6
select
	room_id,
	room_type,
	room_price,
	room_area
from room
order by room_price desc;
	--C7
select
	c.customer_id,
	c.customer_full_name,
	b.room_id,
	b.check_in_date,
	b.check_out_date
from
	customer c
	join booking b on b.customer_id = c.customer_id;
	--C8
select
	c.customer_id,
	c.customer_full_name,
	p.payment_method,
	p.payment_amount
from
	customer c
	join booking b on b.customer_id = c.customer_id
	join payment p on p.booking_id = b.booking_id
order by p.payment_amount desc;
	--C9
select
	customer_id,
	customer_full_name,
	customer_email,
	customer_phone,
	customer_address
from customer
order by customer_full_name asc
limit 3 offset 1;
	--C10
select
	c.customer_id as customer_id,
	c.customer_full_name as customer_name,
	count(b.booking_id) as number_of_bookings
from
	customer c
	join booking b on b.customer_id = c.customer_id
where c.customer_id in
(
	select
	customer_id
	from
		(select
	bkg.customer_id,
	sum(pmt.payment_amount) as payment_total
	from
		booking bkg
		join payment pmt on pmt.booking_id = bkg.booking_id
	group by bkg.customer_id)
	where payment_total>1000

) and c.customer_id in
(	select customer_id from
	(
		select
			c.customer_id as customer_id,
			c.customer_full_name as customer_name,
			count(b.booking_id) as number_of_bookings
		from
			customer c
			join booking b on b.customer_id = c.customer_id
		
		group by c.customer_id
		
	) where number_of_bookings >=2
)
group by c.customer_id
order by c.customer_id asc;
	--C12
select
	c.customer_id,
	c.customer_full_name,
	b.room_id,
	sum(p.payment_amount)
from
	customer c
	join booking b on b.customer_id = c.customer_id
	join payment p on p.booking_id = b.booking_id
group by c.customer_id, b.booking_id
	--C13
select
	customer_id,
	customer_full_name,
	customer_email,
	customer_phone,
	customer_address
from customer
where
	customer_full_name like '%Minh%'
	or customer_address like '%Hanoi%'
order by customer_full_name asc;
	--C14
select
	room_id,
	room_type,
	room_price
from room
order by room_price desc
limit 5 offset 5;
--S3/// View
	--C15
create view roombooked as
select
	r.room_id,
	r.room_type,
	c.customer_id,
	c.customer_full_name
from
	customer c
	join booking b on b.customer_id = c.customer_id
	join room r on r.room_id = b.room_id
where b.check_in_date < '2025-03-10';

select * from roombooked;--checks data
	--C16
create view roombooked_30sqm as
select
	c.customer_id,
	c.customer_full_name,
	r.room_id,
	r.room_area
from
	customer c
	join booking b on b.customer_id = c.customer_id
	join room r on r.room_id = b.room_id
where r.room_area>30;

select * from roombooked_30sqm; --checks data
--S5///Stored Procedure
	--C19
create or replace procedure add_customer(
    p_customer_id int,
    p_customer_full_name varchar(255),
    p_customer_email varchar(255),
    p_customer_phone varchar(20),
    p_customer_address text
)
language plpgsql
as $$
begin
    insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address)
    values (p_customer_id, p_customer_full_name, p_customer_email, p_customer_phone, p_customer_address);
end;
$$;

	-- test C19
call add_customer('C006','Trần Đức An','ducan.tran@techmaster.edu.vn','0381251107','Phường Trà Lý, TP Thái Bình, Hưng Yên');

	--C20
create or replace procedure add_payment(
	p_booking_id int,
	p_payment_method varchar(50),
	p_payment_amount decimal(10, 2),
	p_payment_date date
)
language plpgsql
as $$
begin
	insert into payment(booking_id, payment_method, payment_amount, payment_date)
	values (p_booking_id, p_payment_method, p_payment_amount, p_payment_date);
end;
$$;

	-- test C20
call add_payment(1,'Cash',400.0,'2025-03-05');
