create database qlf1;
use qlf1;
-- tạo bảng
create table teams(
    team_id varchar(5) primary key,
    team_name varchar(100) not null unique,
    engine_supplier varchar(100) not null,
    base_country varchar(50) not null,
    budget_cap decimal(15,2) not null
);

create table drivers(
    driver_id varchar(5) primary key,
    full_name varchar(100) not null,
    team_id varchar(5) not null,
    nationality varchar(50) not null,
    permanent_number int not null unique,
    foreign key (team_id) references teams(team_id)
);

create table races(
    race_id varchar(5) primary key,
    race_name varchar(100) not null unique,
    circuit_name varchar(100) not null,
    race_date date not null,
    total_laps int not null
);

create table results(
    result_id int auto_increment primary key,
    race_id varchar(5) not null,
    driver_id varchar(5) not null,
    grid_position int not null,
    finish_position int,
    points int not null,
    unique (race_id, driver_id),
    foreign key (race_id) references races(race_id),
    foreign key (driver_id) references drivers(driver_id)
);
-- thêm dữ liệu vào bảng
insert into teams values
('T01','Red Bull Racing','Honda RBPT','Austria',135000000.00),
('T02','Mercedes-AMG PETRONAS','Mercedes','Germany',135000000.00),
('T03','Scuderia Ferrari','Ferrari','Italy',135000000.00),
('T04','McLaren Formula 1','Mercedes','UK',135000000.00),
('T05','Aston Martin Aramco','Mercedes','UK',135000000.00);

insert into drivers values
('D01','Max Verstappen','T01','Netherlands',1),
('D02','Sergio Perez','T01','Mexico',11),
('D03','Lewis Hamilton','T02','UK',44),
('D04','Charles Leclerc','T03','Monaco',16),
('D05','Lando Norris','T04','UK',4);

insert into races values
('R01','Bahrain Grand Prix','Bahrain International Circuit','2025-03-02',57),
('R02','Saudi Arabian GP','Jeddah Corniche Circuit','2025-03-09',50),
('R03','Australian Grand Prix','Albert Park Circuit','2025-03-23',58),
('R04','Japanese Grand Prix','Suzuka International Circuit','2025-04-06',53);

insert into results(result_id,race_id,driver_id,grid_position,finish_position,points) values
(1,'R01','D01',1,1,25),
(2,'R01','D02',4,2,18),
(3,'R01','D03',9,7,6),
(4,'R02','D01',1,1,25),
(5,'R02','D04',2,3,15),
(6,'R03','D05',3,1,25),
(7,'R03','D01',1,null,0);
-- câu 4: Tay đua 'D01' thắng chặng R01 và có 
-- thêm vòng chạy nhanh nhất -> cập nhật points tăng thêm 1 (thành 26).
update results
set points = 26
where race_id='R01' and driver_id='D01';

-- câu 5: Đội đua 'T02' thay đổi nhà cung cấp động cơ sang 'Ferrari'.
update teams
set engine_supplier='Ferrari'
where team_id='T02';

-- câu 6: Xóa các kết quả đua có finish_position là NULL (DNF - Did Not Finish). 
delete from results
where finish_position is null;
-- câu 7: Thêm ràng buộc cho cột points: điểm số phải nằm trong khoảng từ 0 đến 26. 
alter table results
add constraint chk_points check(points between 0 and 26);

-- câu 8: Thiết lập giá trị mặc định cho cột engine_supplier trong bảng Teams là 'Unknown'.
alter table teams
alter engine_supplier set default 'Unknown';

-- câu 9: Thêm cột contract_expiry (DATE) vào bảng Drivers để quản lý thời hạn hợp đồng.
alter table drivers
add contract_expiry date;

-- câu 10: Liệt kê các chặng đua diễn ra trong tháng 3 năm 2025.
select * from races
where month(race_date)=3 and year(race_date)=2025;

-- câu 11: Lấy thông tin full_name, nationality của các tay đua thuộc đội đua 'T01'.
select full_name,nationality
from drivers
where team_id='T01';

-- câu  12:	Hiển thị danh sách các đội đua gồm team_id, team_name, 
-- budget_cap, sắp xếp theo ngân sách giảm dần.
select team_id,team_name,budget_cap
from teams
order by budget_cap desc;

-- câu 13: Lấy ra 3 tay đua có số xe (permanent_number) lớn nhất.
select *
from drivers
order by permanent_number desc
limit 3;

-- câu 14: Hiển thị race_name, circuit_name từ bảng Races,
--  bỏ qua chặng đầu tiên và lấy 2 chặng tiếp theo.
select race_name,circuit_name
from races
limit 1,2;

-- câu 15: Cập nhật points bằng 0 cho tất cả các kết quả mà 
-- tay đua không hoàn thành cuộc đua (finish_position IS NULL).
update results
set points=0
where finish_position is null;

-- câu 16: Chuyển đổi toàn bộ nationality trong bảng Drivers thành chữ in hoa.
update drivers
set nationality=upper(nationality);

-- câu 17: Xóa các chặng đua chưa có bất kỳ kết quả (Results) nào được ghi nhận.
delete from races
where race_id not in (
    select race_id from results
);

-- câu 20: Tính tổng điểm (points) của mỗi tay đua tích lũy được qua tất cả các chặng.
select d.full_name,sum(r.points) as tong_diem
from drivers d
join results r on d.driver_id=r.driver_id
group by d.full_name;

-- câu 21: Thống kê số lượng tay đua của mỗi quốc tịch. Chỉ hiển thị những
--  quốc tịch có từ 2 tay đua trở lên tham gia giải.
select nationality,count(*) as so_tay_dua
from drivers
group by nationality
having count(*) >= 2;

-- câu 22: Tìm các chặng đua có total_laps cao hơn số vòng đua 
-- trung bình của tất cả các chặng trong mùa giải.
select race_name,total_laps
from races
where total_laps > (
    select avg(total_laps) from races
);

-- câu 24: Liệt kê danh sách các đội đua sử dụng động cơ 'Mercedes'.
select team_name
from teams
where engine_supplier='Mercedes';
