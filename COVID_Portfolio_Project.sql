SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 1,2


--COMPARING TOTAL CASES TO TOTAL DEATHS
SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location LIKE '%ghana%'
AND continent IS NOT NULL
ORDER BY 1,2


--COMPARING TOTAL CASES AND POPULATION
SELECT Location, date, population, total_cases, (total_cases/population)*100 AS InfectionPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%'
WHERE continent IS NOT NULL
ORDER BY 1,2


--HIGHEST INFECTION RATES COMPARED TO POP.
SELECT Location, population, MAX(total_cases) AS HighestInfectionCount, (MAX(total_cases)/population)*100 AS TotalInfectionPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%'
WHERE continent IS NOT NULL
GROUP BY Location, population
ORDER BY TotalInfectionPercentage DESC


--HIGHEST DEATH COUNT BY POP.
SELECT Location, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%
WHERE continent IS NOT NULL
GROUP BY Location
ORDER BY TotalDeathCount DESC


--HIGHEST DEATH COUNT BY CONTINENT
SELECT continent, MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC


--GLOBAL NUMBERS
SELECT date, SUM(new_cases) AS Total_Cases, SUM(CAST(new_deaths AS INT)) AS Total_Deaths, SUM(CAST(new_deaths AS INT))/SUM(new_cases) AS DeathPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%'
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY 1,2

SELECT SUM(new_cases) AS Total_Cases, SUM(CAST(new_deaths AS INT)) AS Total_Deaths, SUM(CAST(new_deaths AS INT))/SUM(new_cases) AS DeathPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%'
WHERE continent IS NOT NULL
ORDER BY 1,2


SELECT * 
FROM PortfolioProject..CovidVaccination
ORDER BY 3, 4

SELECT * 
FROM PortfolioProject..CovidDeaths
ORDER BY 3, 4


--COMPARE TOTAL POP. TO VACCINATIONS
SELECT * 
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS INT)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS PeopleVaccinatedRolling
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2, 3


--USING CTE
WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, PeopleVaccinatedRolling)
AS
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS INT)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS PeopleVaccinatedRolling
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
)
SELECT *, (PeopleVaccinatedRolling/population)*100
FROM PopvsVac


--USING TEMP TABLE
DROP TABLE IF EXISTS PopulationPercentVaccinated
CREATE TABLE PopulationPercentVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
PeopleVaccinatedRolling numeric
)
INSERT INTO PopulationPercentVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS INT)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS PeopleVaccinatedRolling
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL

SELECT *, (PeopleVaccinatedRolling/population)*100
FROM PopulationPercentVaccinated

--CREATING VIEWS FOR LATER VIZ
CREATE VIEW PopulationPercentVaccinateds AS 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS INT)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) AS PeopleVaccinatedRolling
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccination vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent IS NOT NULL

CREATE VIEW DeathPercentage AS
SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location LIKE '%ghana%'
AND continent IS NOT NULL

CREATE VIEW InfectionPercentage AS
SELECT Location, date, population, total_cases, (total_cases/population)*100 AS InfectionPercentage
FROM PortfolioProject..CovidDeaths
--WHERE location LIKE '%ghana%'
WHERE continent IS NOT NULL





























































































































































