USE locced_in;
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2005' AS Year, "2005 [YR2005]" AS VALUE 
INTO #Air_Long 
FROM data WHERE "2005 [YR2005]" IS NOT NULL 
UNION ALL 
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2006', "2006 [YR2006]" FROM data 
WHERE "2006 [YR2006]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2007', "2007 [YR2007]" FROM data
WHERE "2007 [YR2007]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2008', "2008 [YR2008]" FROM data
WHERE "2008 [YR2008]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2009', "2009 [YR2009]" FROM data
WHERE "2009 [YR2009]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2010', "2010 [YR2010]" FROM data
WHERE "2010 [YR2010]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2011', "2011 [YR2011]" FROM data
WHERE "2011 [YR2011]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2012', "2012 [YR2012]" FROM data
WHERE "2012 [YR2012]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2013', "2013 [YR2013]" FROM data
WHERE "2013 [YR2013]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2014', "2014 [YR2014]" FROM data
WHERE "2014 [YR2014]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2015', "2015 [YR2015]" FROM data
WHERE "2015 [YR2015]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2016', "2016 [YR2016]" FROM data
WHERE "2016 [YR2016]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2017', "2017 [YR2017]" FROM data
WHERE "2017 [YR2017]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2018', "2018 [YR2018]" FROM data
WHERE "2018 [YR2018]" IS NOT NULL
UNION ALL
SELECT [Series Name],[Series Code], [Country Name], [Country Code], '2019', "2019 [YR2019]" FROM data
WHERE "2019 [YR2019]" IS NOT NULL;

SELECT DISTINCT
    ROW_NUMBER() OVER (ORDER BY [Series Code]) AS SeriesKey,
    [Series Code],  [Series Name]
INTO DimSeries
FROM #Air_Long;

SELECT DISTINCT
    ROW_NUMBER() OVER (ORDER BY [Country Code]) AS CountryKey,
    [Country Code], [Country Name]
INTO DimCountry
FROM #Air_Long;

-- For DimSeries
CREATE TABLE DimSeries_New (
    SeriesKey BIGINT IDENTITY(1,1) PRIMARY KEY, 
    [Series Code] NVARCHAR(MAX), 
    [Series Name] NVARCHAR(MAX)
);

-- For DimCountry
CREATE TABLE DimCountry_New (
    CountryKey BIGINT IDENTITY(1,1) PRIMARY KEY, 
    [Country Code] NVARCHAR(MAX), 
    [Country Name] NVARCHAR(MAX)
);

-- Insert data into the new table 
INSERT INTO DimSeries_New ([Series Code], [Series Name])
SELECT DISTINCT [Series Code], [Series Name]
FROM DimSeries;

-- Insert data into the new table
INSERT INTO DimCountry_New ([Country Code], [Country Name])
SELECT DISTINCT [Country Code], [Country Name]
FROM DimCountry;

-- Create the fact table
SELECT
    S.SeriesKey,    -- Foreign Key
    C.CountryKey,   -- Foreign Key
    ATL.[Year],     -- Time attribute 
    ATL.[Value]     -- The Measure
INTO Fact_Air
FROM #Air_Long ATL
INNER JOIN DimSeries_New S 
    ON ATL.[Series Code] = S.[Series Code]
INNER JOIN DimCountry_New C 
    ON ATL.[Country Code] = C.[Country Code]
WHERE ATL.[Value] IS NOT NULL;

-- Renamed the column to DimCountry & Dim Series 

-- After Fact_Air is successfully created
ALTER TABLE Fact_Air
ADD CONSTRAINT FK_Fact_Series
FOREIGN KEY (SeriesKey) REFERENCES DimSeries (SeriesKey);

ALTER TABLE Fact_Air
ADD CONSTRAINT FK_Fact_Country
FOREIGN KEY (CountryKey) REFERENCES DimCountry (CountryKey);

ALTER TABLE DimCountry
ADD Region NVARCHAR(50);

UPDATE DimCountry 
SET Region =
    CASE WHEN [Country Name] IN ('Austria','Belgium','Bulgaria','Croatia','Cyprus','Czech Republic','Denmark','Estonia',
        'Finland','France','Germany','Greece','Hungary','Ireland','Italy','Latvia','Lithuania',
        'Luxembourg','Malta','Netherlands','Poland','Portugal','Romania','Slovak Republic','Slovenia',
        'Spain','Sweden','Albania', 'Andorra', 'Belarus', 'Bosnia and Herzegovina', 'Switzerland', 'Channel Islands', 
         'Faroe Islands', 'United Kingdom', 'Gibraltar', 'Gambia, The', 'Isle of Man', 'Iceland', 'Liechtenstein', 'Monaco', 'Moldova', 
         'North Macedonia', 'Montenegro', 'Norway', 'San Marino', 'Serbia', 'Ukraine', 'Kosovo') THEN 'Europe' 
        WHEN [Country Name] IN ( 'Algeria','Angola','Benin','Botswana','Burkina Faso','Burundi','Cabo Verde','Cameroon',
        'Central African Republic','Chad','Comoros','Congo, Rep.','Congo, Dem. Rep.',
        'Djibouti','Egypt','Equatorial Guinea','Eritrea','Eswatini','Ethiopia','Gabon','Gambia',
        'Ghana','Guinea','Guinea-Bissau','Ivory Coast','Kenya','Lesotho','Liberia','Libya',
        'Madagascar','Malawi','Mali','Mauritania','Mauritius','Morocco','Mozambique','Namibia',
        'Niger','Nigeria','Rwanda','Sao Tome and Principe','Senegal','Seychelles','Sierra Leone',
        'Somalia','South Africa','South Sudan','Sudan','Tanzania','Togo','Tunisia','Uganda',
        'Zambia','Zimbabwe') THEN 'Africa'
        WHEN [Country Name] IN ( 'Afghanistan','Armenia','Azerbaijan','Bahrain','Bangladesh','Bhutan','Brunei','Cambodia',
        'China','Georgia','India','Indonesia','Iran, Islamic Rep.','Iraq','Israel','Japan','Jordan',
        'Kazakhstan','Kuwait','Kyrgyz Republic','Lao PDR','Lebanon','Malaysia','Maldives','Mongolia',
        'Myanmar','Nepal','Oman','Pakistan','Palestine','Philippines','Qatar',
        'Saudi Arabia','Singapore','Korea, Rep.','Sri Lanka','Syrian Arab Republic','Taiwan','Tajikistan',
        'Thailand','Turkey','Turkmenistan','United Arab Emirates','Uzbekistan',
        'Vietnam','Yemen', 'Brunei Darussalam', 'Egypt, Arab Rep.', 'Hong Kong SAR, China', 'Macao SAR, China',
         'South Asia', 'Timor-Leste', 'Yemen, Rep.') THEN 'Asia'
        WHEN [Country Name] IN ('Antigua and Barbuda','Bahamas','Barbados','Belize','Canada','Costa Rica','Cuba','Dominica',
        'Dominican Republic','El Salvador','Grenada','Guatemala','Haiti','Honduras','Jamaica',
        'Mexico','Nicaragua','Panama','St. Kitts and Nevis','St. Lucia',
        'St. Vincent and the Grenadines','Trinidad and Tobago','United States','Virgin Islands (U.S.)', 'Bahamas, The', 
        'Cayman Islands', 'Greenland', 'St. Martin (French Part)', 'Puerto Rico', 'Sint Maarten (Dutch Part)', 
        'Turks and Caicos Islands') THEN 'North America'
        WHEN [Country Name] IN ('Argentina','Bolivia','Brazil','Chile','Colombia','Ecuador','Guyana','Paraguay','Peru',
        'Suriname','Uruguay','Venezuela','Aruba', 'Curacao', 'Venezuela, RB') THEN 'South America'
        WHEN [Country Name] IN ('Australia', 'American Samoa', 'Fiji', 'Micronesia, Fed. Sts.', 'Guam', 'Kiribati', 'Marshall Islands', 
        'Northern Mariana Islands', 'New Caledonia', 'Nauru', 'New Zealand', 'Palau', 'Papua New Guinea', 'French Polynesia',
        'Solomon ISlands', 'Tonga', 'Tuvalu', 'Vanuatu', 'Samoa') THEN 'Oceania'
        ELSE 'Other' 
        END WHERE Region IS NULL;


select * from data;
SELECT * FROM #Air_Long;
select * from DimSeries;
select * from DimCountry;
select * from Fact_Air;

