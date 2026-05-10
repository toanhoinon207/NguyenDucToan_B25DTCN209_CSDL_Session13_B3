use rikkeiclinicdb;

create table Price_Changes_Log (
    log_id int auto_increment primary key,
    medicine_id int not null,
    old_price decimal(18, 2) not null,
    new_price decimal(18, 2) not null,
    change_type varchar(20) not null,
    difference_amount decimal(18, 2) not null,
    changed_at datetime default current_timestamp,
    foreign key (medicine_id) references Medicines(medicine_id)
);

delimiter //
create trigger ValidateMedicinePrice
before update on Medicines
for each row
begin
    if new.price <= 0 then
        signal sqlstate '45000'
        set message_text = 'Lỗi: Giá thuốc mới không hợp lệ!';
    end if;
end //
delimiter ;

delimiter //
create trigger LogMedicinePriceChanges
after update on Medicines
for each row
begin
    declare v_change_type varchar(20);
    declare v_difference decimal(18,2);

    if old.price <> new.price then
        if new.price > old.price then
            set v_change_type = 'Tăng giá';
            set v_difference = new.price - old.price;
        ELSE
            set v_change_type = 'Giảm giá';
            set v_difference = old.price - new.price;
        end if;

        insert into Price_Changes_Log(medicine_id, old_price, new_price, change_type, difference_amount)
        values
			(old.medicine_id, old.price, new.price, v_change_type, v_difference);
    end if;
end //
delimiter ;

update Medicines
set price = 20000
where medicine_id = 1;

update Medicines
set price = 12000
where medicine_id = 1;

update Medicines
set stock = 300
where medicine_id = 1;

update Medicines
set price = -5000
where medicine_id = 1;

