--Normalization Task:
--Normalize the provided AwardData table into 3NF.
--Separate multiple directors, actors, and studios into appropriate tables.
--Create atomic fields for awards (one category and one year per row).
--Design appropriate primary keys and foreign keys.
--Submit your CREATE TABLE scripts and INSERT statements for the normalized structure.

-- normalizing and creating the database and tables
Create Database AwardData;

Create Table Movies (
movie_ID Int Primary Key Identity(1,1),
movie_title varchar(255) Not Null,
release_year Int not null
);

Create Table Directors (
director_ID Int Primary Key Identity(1,1),
director_fname varchar(50) not null,
director_lname varchar(50) not null
);

Create Table Movie_Director (
movie_ID Int,
director_ID Int,
Primary Key(movie_id, director_id),
Foreign Key (movie_id) References Movies(movie_id) on delete cascade,
Foreign Key (director_id) References Directors(director_id) on delete cascade
);

Create Table Actors (
actor_ID Int Primary Key Identity(1,1),
actor_fname varchar(50) not null,
actor_midname nvarchar(255),
actor_lname varchar(50) not null
);

Create Table Movie_Actor (
movie_ID Int,
actor_ID Int,
Primary Key(movie_id, actor_id),
Foreign Key (movie_id) References Movies(movie_id) on delete cascade,
Foreign Key (actor_id) References Actors(actor_id) on delete cascade
);

Create Table Studios (
studio_ID Int Primary Key Identity(1,1),
studio_name nvarchar(255) not null
);

Create Table Movie_Studio (
movie_ID Int,
studio_ID Int,
Primary Key(movie_id, studio_id),
Foreign Key (movie_id) References Movies(movie_id) on delete cascade,
Foreign Key (studio_id) References Studios(studio_id) on delete cascade
);

Create Table Awards (
award_ID Int Primary Key Identity(1,1),
award_name nvarchar(255) not null
);

Create Table Movie_Award (
award_ID Int, 
movie_ID Int,
year_awarded INT not null,
Primary Key (award_id, movie_id),
Foreign Key (award_id) References Awards(award_id),
Foreign Key (movie_id) References Movies(movie_id) on delete cascade
);

-- inserting data

INSERT INTO Movies (movie_title, release_year)
	VALUES ('Everything Everywhere All At Once', 2022),
		   ('The Power of the Dog', 2021),
		   ('CODA', 2021),
		   ('Nomadland', 2020),
		   ('1917', 2019);	

INSERT INTO Actors (actor_fname, actor_midname, actor_lname)
	Values ('Michelle', null,'Yeoh'),
		   ('Ke', 'Huy', 'Quan'),
		   ('Benedict', null, 'Cumberbatch'),
		   ('Kirsten', null, 'Dunst'),
		   ('Emilia', null, 'Jones'),
		   ('Troy', null, 'Kotsur'),
		   ('Frances', null, 'McDormand'),
		   ('George', null, 'MacKay'),
		   ('Dean-Charles', null, 'Chapman');

INSERT INTO Directors (director_fname, director_lname)
	VALUES	('Daniel', 'Kwan'),
			('Daniel', 'Scheinert'),
			('Jane', 'Campion'),
			('Sian', 'Heder'),
			('Chloé', 'Zhao'),
			('Sam', 'Mendes');

INSERT INTO Awards (award_name)
	VALUES ('Best Picture'),
		   ('Best Director'),
		   ('Best Cinematography');

INSERT INTO Studios (studio_name)
	VALUES ('A24'),
		   ('Netflix'),
		   ('Apple TV+'),
		   ('Searchlight Pictures'),
		   ('DreamWorks'),
		   ('Universal');

INSERT INTO Movie_Actor (movie_id, actor_id)
	VALUES (1, 1),
		   (1, 2),
		   (2, 3),
		   (2, 4),
		   (3, 5),
		   (3, 6),
		   (4, 7),
		   (5, 8),
		   (5, 9);

INSERT INTO Movie_Award (award_ID, movie_ID, year_awarded)
	VALUES (1, 1, 2023),
		   (2, 1, 2023),
		   (2, 2, 2022),
		   (1, 3, 2022),
		   (1, 4, 2021),
		   (2, 4, 2021),
		   (3, 5, 2020);

INSERT INTO Movie_Director (movie_id, director_id)
	VALUES (1, 1),
		   (1, 2),
		   (2, 3),
		   (3, 4),
		   (4, 5),
		   (5, 6);

Insert Into Movie_Studio (movie_id, studio_id)
	VALUES (1, 1),
		   (2, 2),
		   (3, 3),
		   (4, 4),
		   (5, 5),
		   (5, 6);

 --Complex Join Query:
--Write a query to list all award-winning movies, displaying:
--Movie Title, Director Name, Lead Actor Name, Studio Name, Award Category
Select [Movie Title], [Director Name], [Lead Actor Name], [Studio Name], [Award Category]
From (Select Distinct movie_ID, String_agg(movie_title, ', ') [Movie Title]
From Movies
Group By movie_ID) M
join (Select Distinct movie_ID, String_agg(CONCAT(director_fname, ' ', director_lname), ', ') AS [Director Name] 
From Directors D
join Movie_Director MD on D.director_ID = MD.director_ID
Group By movie_ID) DD on DD.movie_ID = M.movie_ID
join (Select Distinct movie_ID, STRING_AGG(A1.award_name, ', ') AS [Award Category]
From (Select Distinct movie_id, A.award_ID
From Awards A
join Movie_Award MA on MA.award_ID = A.award_ID) AW
join Awards A1 on A1.award_ID = AW.award_ID
Group By AW.movie_ID) AA on AA.movie_ID = M.movie_ID
join (Select Distinct movie_ID, String_Agg(CONCAT(actor_fname, ' ', COALESCE(actor_midname + ' ', ''), actor_lname), ', ') AS [Lead Actor Name]
From Actors AC
join Movie_Actor MAC on AC.actor_ID = MAC.actor_ID
group by movie_ID) ACA on ACA.movie_ID = M.movie_ID
join (Select Distinct movie_ID, String_agg(studio_name, ', ') AS [Studio Name] 
From Studios S
join Movie_Studio MS on S.studio_ID = MS.studio_ID
Group By movie_ID) SSM on SSM.movie_ID = M.movie_ID;

--Subqueries and Correlated Queries:
--Write a query to find actors who have won more than one award.
--Write a query to find the director(s) whose films have the highest average award count.
--Create your own Subquery 
--Create your own Correlated Query

-- actors who have one more than one award 
Select Distinct AC.actor_ID, CONCAT(AC.actor_fname, ' ', COALESCE(AC.actor_midname + ' ', ''), AC.actor_lname) As ActorName
From Actors AC
Where AC.actor_ID in (Select MAC.Actor_ID
From Movie_Award MA 
join Movie_Actor MAC on MAC.movie_ID = MA.movie_ID
Group By MAC.actor_ID 
Having Count(*) > 1);

-- director with highest average award count - awards per movie
Select D.director_ID, CONCAT(D.director_fname, ' ', D.director_lname) AS [Director Name]
From Directors D
join Movie_Director MD on MD.director_ID = D.director_ID
join Movie_Award MA on MA.movie_id = MD.movie_id
Group By D.director_ID, CONCAT(D.director_fname, ' ', D.director_lname)
Having Count(Distinct MA.award_ID)/Count(Distinct MA.movie_id) in (Select Max(TotalAwards) HighestAverage
From (Select director_id, Count(Distinct MA.award_id)/Count(Distinct M.movie_id) TotalAwards
From Movie_Director MD 
join Movie_Award MA on MA.movie_id = MD.movie_id
join Movies M on M.movie_ID = MA.movie_ID
Group By Director_id) TA
);

-- subquery 
-- movies with awards given in 2021
Select M.movie_ID, M.movie_title
from Movies M
Where M.movie_ID in (Select MA.movie_ID
From Movie_Award MA
Where year_awarded = 2021);

-- correlated query
-- find directors that directed a movie that won 'Best Director' award
Select D.director_ID, CONCAT(D.director_fname, ' ', D.director_lname) AS [Director Name]
From Directors D
join Movie_Director MD on D.director_ID = MD.director_ID
Where exists (Select 1 From Movie_Award MA Where MA.movie_ID = MD.movie_ID and award_ID = 2);

--Window Functions:
--Write a query that shows all studios and the running total of awards their movies have won.
--Rank directors by the total number of awards their films have received.

-- all studios with running total of awards
Select Distinct S.studio_ID, S.studio_name, RunningTotalAwards
From Studios S
join (Select S1.studio_id, Sum(Awds) over (order by S1.Studio_ID) As RunningTotalAwards
From Studios S1 
join (Select Distinct MS.studio_ID, MA.award_id, MA.movie_ID, 
Case When RowNumber = 1 then 1 
when RowNumber > 1 Then 0 End As Awds 
from Movie_Studio MS  
join Movie_Award MA on MS.movie_ID = MA.movie_ID 
join (Select Distinct MS2.studio_ID, MS2.movie_ID, MA2.award_ID, 
ROW_NUMBER() over (partition by MS2.Movie_Id, MA2.Award_ID Order by MS2.Movie_ID, MA2.Award_id) As RowNumber
From Movie_Studio MS2 join Movie_Award MA2 on MA2.movie_ID = MS2.movie_ID) RN on RN.studio_ID = MS.studio_ID)
RT on RT.studio_ID = S1.studio_ID) TA on TA.studio_ID = S.studio_ID;

-- rank directors by total awards recieved
Select D.director_ID, D.director_fname + ' ' + D.director_lname [Director Name], Dense_Rank() over (order by DA.TotalAwards) As DirectorRank 
From Directors D
join (Select MD.director_ID, Count(*) as TotalAwards  
From Movie_Director MD 
join Movie_Award MA on MD.movie_ID = MA.movie_ID
Group By MD.director_ID) DA on D.director_ID = DA.director_ID;

--CTEs:
--Using a CT, find all studios that have produced at least 3 award-winning films, along with the total number of awards.

-- studios with at least 3 award winning films, with total number of awards
With StudioAwards as (
Select S.studio_ID, S.studio_name, Count(Distinct award_ID) As TotalAwards
From Studios S
join Movie_Studio MS on S.studio_id = MS.studio_ID
join Movie_Award MA on MS.movie_ID = MA.movie_ID
Group By S.studio_ID, S.studio_name
Having Count(Distinct award_ID) >= 3)
 
 Select * From StudioAwards

 