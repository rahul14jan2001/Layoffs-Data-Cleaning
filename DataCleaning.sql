-- Data Cleaning
use world_layoffs;

-- Import the raw data

select * from layoffs;

-- Creating Staging table
--    1. Remove or Check Duplicates
--    2. Standardize the Data
--    3. Null Values or blank values
--    4. Remove Any Columns

Create table datacleaning Like layoffs;
select * from datacleaning;
Insert datacleaning select * from layoffs;
select * from datacleaning;

-- 1. Remove or Check Duplicates
With duplicate_cte as
(
select *, row_number() over(
partition by company, location, total_laid_off, `date`, percentage_laid_off, industry, stage, funds_raised, country) as row_num
from datacleaning
)
select * from duplicate_cte where row_num > 1;

select * from datacleaning where company = 'Cazoo';


commit;

CREATE TABLE `datacleaning2` (
  `company` text,
  `location` text,
  `total_laid_off` text,
  `date` text,
  `percentage_laid_off` text,
  `industry` text,
  `stage` text,
  `funds_raised` int DEFAULT NULL,
  `country` text,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from datacleaning2;

insert into datacleaning2
select *, row_number() over(
partition by company, location, total_laid_off, `date`, percentage_laid_off, industry, stage, funds_raised, country) as row_num
from datacleaning;

set SQL_SAFE_UPDATES= 1;

Delete from datacleaning2 where row_num > 1;

select *  from datacleaning2 where row_num > 1;

-- Standardizing data or Handling Null Values

select company, trim(company) as Trim from datacleaning2;

Update datacleaning2 set company = trim(company);

select distinct industry from datacleaning2 order by 1;

select distinct location from datacleaning2 order by 1;

select distinct country from datacleaning2 order by 1;

-- if there is null value do this
-- Select * from datacleaning2 where  industry is null or industry = '';
-- select * from datacleaning2 d1 Join datacleaning2 d2 
-- 	on d1.company = d2.company where (d1.industry is null or d1.industry = '')
--     and d2.industry is not null;

-- update datacleaning2 set industry = null where industry ='';

-- update datacleaning2 d1 Join datacleaning2 d2 
-- 	on d1.company = d2.company 
--     set d1.industry = d2.industry
--     where d1.industry is null
--     and d2.industry is not null;

-- select * from datacleaning2;
-- ****************************************************************   --

-- Formatting date column
select `date`, STR_TO_DATE(`date`, '%m/%d/%Y')as dateChange from datacleaning2;

update datacleaning2 set `date` = STR_TO_DATE(`date`, '%m/%d/%Y');
select * from Datacleaning2;
Alter Table datacleaning2 modify column `date` DATE;

-- Final table cleanup
Delete from datacleaning2 where total_laid_off = '' and percentage_laid_off = '';

alter table datacleaning2 drop column row_num;

select * from datacleaning2;