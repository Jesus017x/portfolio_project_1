SELECT *
FROM portfolio_project1.dbo.Covid_Deaths
WHERE continent IS NOT NULL
ORDER BY 3, 4

--SELECT *
--FROM portfolio_project1.dbo.Covid_Vaccinations
--ORDER BY 3, 4

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM portfolio_project1.dbo.Covid_Deaths
ORDER BY 1, 2

-- Looking at Total Cases vs Total Deaths

SELECT location, date, total_cases, total_deaths, (total_deaths / total_cases) * 100 AS DeathPercentage
FROM portfolio_project1.dbo.Covid_Deaths
WHERE location like '%states%'
ORDER BY 1, 2

-- Looking at Total Cases vs Population

SELECT location, date, population, total_cases, (total_cases / population) * 100 AS PercentPopulationInfected
FROM portfolio_project1.dbo.Covid_Deaths
--WHERE location like '%states%'
ORDER BY 1, 2

-- Looking at Countries with Highest Infection Rate compared to Population

SELECT location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases / population)) * 100 AS PercentPopulationInfected
FROM portfolio_project1.dbo.Covid_Deaths
--WHERE location like '%states%'
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC

-- Showing Countries with Highest Death Counts per Population

SELECT location, MAX(total_deaths) AS TotalDeathCount
FROM portfolio_project1.dbo.Covid_Deaths
--WHERE location like '%states%'
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC 


-- Showing continent with the highest deathcounts

SELECT continent, MAX(total_deaths) AS TotalDeathCount
FROM portfolio_project1.dbo.Covid_Deaths
--WHERE location like '%states%'
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC



-- GLOBAL NUMBERS

SELECT SUM(new_cases) AS total_cases, SUM(new_deaths) AS total_deaths, SUM(new_deaths)/SUM(new_cases) * 100 as DeathPercentage
FROM portfolio_project1.dbo.Covid_Deaths
WHERE continent IS NOT NULL
--GROUP BY date
ORDER BY 1, 2


-- USE CTE
-- Total Population vs Vaccinations
WITH PopvsVac (continent, location, date, population, new_vaccionation, rolling_people_vaccinated)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (Partition by dea.location ORDER BY dea.location, dea.date)
FROM portfolio_project1.dbo.Covid_Deaths dea
JOIN portfolio_project1.dbo.Covid_Vaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
--ORDER BY 2, 3
)
SELECT *, (rolling_people_vaccinated/population) * 100
FROM PopvsVac




-- TEMP TABLE
DROP TABLE IF EXISTS #percent_population_vaccinated
CREATE TABLE #percent_population_vaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rolling_people_vaccinated numeric
)

INSERT INTO #percent_population_vaccinated

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as rolling_people_vaccinated
FROM portfolio_project1.dbo.Covid_Deaths dea
JOIN portfolio_project1.dbo.Covid_Vaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
--WHERE dea.continent IS NOT NULL
--ORDER BY 2, 3

SELECT *, (rolling_people_vaccinated/population) * 100 AS rolling_percentage_vaccinated
FROM #percent_population_vaccinated



-- CREATING VIEW TO STORE DATA FOR LATER VISUALIZATIONS

CREATE VIEW percent_population_vaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, SUM(vac.new_vaccinations) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as rolling_people_vaccinated
FROM portfolio_project1.dbo.Covid_Deaths dea
JOIN portfolio_project1.dbo.Covid_Vaccinations vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
--ORDER BY 2, 3

SELECT *
FROM percent_population_vaccinated