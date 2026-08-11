USE Covid_Project;
WITH Death_data AS (
SELECT Location, date, total_cases, new_cases, total_deaths, population 
from dbo.covid_dEATHS
)

SELECT 
Location, 
YEAR(date),
Total_cases,
Total_deaths,
ROUND((Total_deaths*1.0/total_cases*100), 2 ) as death_Percentage
FROM dbo.Covid_Deaths
where location like '%states%'
order by 1,2 

SELECT 
Location, 
YEAR(date),
Total_cases,
population,
ROUND((total_cases*1.0/population*100), 2 ) as percent_population_infected
FROM dbo.Covid_Deaths
where location like '%states%'
order by 1,2

SELECT 
Location, 
population,
MAX(Total_cases) Highest_count,
MAX(ROUND((total_cases*1.0/population*100), 2 )) as percent_population_infected
FROM dbo.Covid_Deaths
group by [location], population
order by 4 desc


SELECT 
Location, 
population,
MAX(total_deaths) Total_deaths,
MAX(ROUND((total_deaths*1.0/population*100), 2 )) as percent_population_death
FROM dbo.Covid_Deaths
group by [location], population
order by 3 desc


SELECT 
continent,
MAX(total_deaths) Total_deaths
FROM dbo.Covid_Deaths
where continent is not null 
group by continent
order by 2 desc


SELECT 
YEAR(date), 
SUM(new_cases),
SUM(new_deaths),
(SUM(new_deaths)*1.0/SUM(new_cases))*100 as death_percentage_global
from dbo.Covid_Deaths
group by YEAR(Date)

WITH Popvsvac AS (

    SELECT 
    d.continent,
    d.[location],
    YEAR(d.[date]) as date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) over (partition by d.location order by d.location, d.date) as rolling_people_vaccinated
    --rolling_people_vaccinated/d.population*100 
    FROM dbo.Covid_deaths d
        left join dbo.Covid_Vaccinations1 v
        on d.[location]=v.[Location] and d.date=v.date
        where d.continent is not null 
)

SELECT *, rolling_people_vaccinated/population*100  FROM Popvsvac

CREATE TABLE #Percent_population_vaccinated
(
    continent nvarchar(50),
    location nvarchar(50),
    date datetime,
    population numeric,
    new_vaccinations numeric, 
    rolling_people_vaccinated numeric 

)
INSERT INTO  #Percent_population_vaccinated
  SELECT 
    d.continent,
    d.[location],
    YEAR(d.[date]) as date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) over (partition by d.location order by d.location, d.date) as rolling_people_vaccinated
    --rolling_people_vaccinated/d.population*100 
    FROM dbo.Covid_deaths d
        left join dbo.Covid_Vaccinations1 v
        on d.[location]=v.[Location] and d.date=v.date
        where d.continent is not null 

SELECT *, rolling_people_vaccinated/population*100  FROM #Percent_population_vaccinated

CREATE VIEW Percent_population_vaccinated as (
     SELECT 
    d.continent,
    d.[location],
    YEAR(d.[date]) as date,
    d.population,
    v.new_vaccinations,
    SUM(v.new_vaccinations) over (partition by d.location order by d.location, d.date) as rolling_people_vaccinated
    --rolling_people_vaccinated/d.population*100 
    FROM dbo.Covid_deaths d
        left join dbo.Covid_Vaccinations1 v
        on d.[location]=v.[Location] and d.date=v.date
        where d.continent is not null 
)