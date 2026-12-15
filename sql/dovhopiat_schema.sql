-- ============================================================================
-- Umela inteligence - Generovani dat (Microsoft SQL Server)
-- Autor: Viacheslav Dovhopiat
-- Soubor: dovhopiat_schema.sql (DDL - struktura databaze, omezeni a indexy)
-- Tema: E-shop (analyticka prodejna data)
-- Navrh schematu (opravena verze):
--   1. Pridana ceska kolace COLLATE Czech_CI_AS pro bezpecne ulozeni diakritiky
--   2. Zmena Produkty.SKU z VARCHAR(20) na NVARCHAR(20) + ASCII format kodu
--   3. Pridana domenova CHECK omezeni (PSC, Email, Segment, Marze, Stav, Platba)
--   4. Pridano UNIQUE (ObjednavkaID, ProduktID) v PolozkyObjednavky
--   5. Pridany neklastrovane indexy nad cizimi klici a datem objednavky
-- ============================================================================

IF DB_ID(N'EshopAnalytikaDB') IS NULL
BEGIN
    CREATE DATABASE EshopAnalytikaDB COLLATE Czech_CI_AS;
END
GO

USE EshopAnalytikaDB;
GO

SET NOCOUNT ON;
GO

-- Odstraneni existujicich tabulek (v opacnem poradi kvuli cizim klicum)
IF OBJECT_ID(N'dbo.PolozkyObjednavky', N'U') IS NOT NULL DROP TABLE dbo.PolozkyObjednavky;
IF OBJECT_ID(N'dbo.Objednavky', N'U') IS NOT NULL DROP TABLE dbo.Objednavky;
IF OBJECT_ID(N'dbo.Produkty', N'U') IS NOT NULL DROP TABLE dbo.Produkty;
IF OBJECT_ID(N'dbo.Zakaznici', N'U') IS NOT NULL DROP TABLE dbo.Zakaznici;
GO

-- 1. Tabulka Zakaznici (500 zaznamu)
CREATE TABLE dbo.Zakaznici (
    ZakaznikID INT NOT NULL CONSTRAINT PK_Zakaznici PRIMARY KEY,
    Jmeno NVARCHAR(50) NOT NULL,
    Prijmeni NVARCHAR(50) NOT NULL,
    Email NVARCHAR(120) NOT NULL CONSTRAINT UQ_Zakaznici_Email UNIQUE,
    Mesto NVARCHAR(80) NOT NULL,
    PSC CHAR(5) NOT NULL,
    Segment NVARCHAR(20) NOT NULL,
    DatumRegistrace DATE NOT NULL,
    CONSTRAINT CK_Zakaznici_PSC CHECK (PSC LIKE '[0-9][0-9][0-9][0-9][0-9]'),
    CONSTRAINT CK_Zakaznici_Email CHECK (Email LIKE '%_@_%._%'),
    CONSTRAINT CK_Zakaznici_Segment CHECK (Segment IN (N'B2C', N'VIP', N'B2B'))
);
GO

-- 2. Tabulka Produkty (500 zaznamu)
CREATE TABLE dbo.Produkty (
    ProduktID INT NOT NULL CONSTRAINT PK_Produkty PRIMARY KEY,
    SKU NVARCHAR(20) NOT NULL CONSTRAINT UQ_Produkty_SKU UNIQUE,
    NazevProduktu NVARCHAR(120) NOT NULL CONSTRAINT UQ_Produkty_Nazev UNIQUE,
    Kategorie NVARCHAR(60) NOT NULL,
    NakupniCena DECIMAL(10, 2) NOT NULL CONSTRAINT CK_Produkty_NakupniCena CHECK (NakupniCena >= 0),
    ProdejniCena DECIMAL(10, 2) NOT NULL CONSTRAINT CK_Produkty_ProdejniCena CHECK (ProdejniCena >= 0),
    SklademKs INT NOT NULL CONSTRAINT CK_Produkty_SklademKs CHECK (SklademKs >= 0),
    CONSTRAINT CK_Produkty_Marze CHECK (ProdejniCena >= NakupniCena),
    CONSTRAINT CK_Produkty_Kategorie CHECK (Kategorie IN (
        N'Notebooky a PC', N'Smartphony', N'Příslušenství',
        N'Audio a TV', N'Monitory', N'Chytrá domácnost'
    ))
);
GO

-- 3. Tabulka Objednavky (10 000 zaznamu)
CREATE TABLE dbo.Objednavky (
    ObjednavkaID INT NOT NULL CONSTRAINT PK_Objednavky PRIMARY KEY,
    ZakaznikID INT NOT NULL,
    DatumObjednavky DATETIME2(0) NOT NULL,
    StavObjednavky NVARCHAR(30) NOT NULL,
    PlatebniMetoda NVARCHAR(40) NOT NULL,
    CelkovaCastka DECIMAL(12, 2) NOT NULL CONSTRAINT CK_Objednavky_CelkovaCastka CHECK (CelkovaCastka >= 0),
    CONSTRAINT FK_Objednavky_Zakaznici FOREIGN KEY (ZakaznikID) REFERENCES dbo.Zakaznici(ZakaznikID),
    CONSTRAINT CK_Objednavky_Stav CHECK (StavObjednavky IN (
        N'Zpracovává se', N'Odesláno', N'Doručeno', N'Zrušeno'
    )),
    CONSTRAINT CK_Objednavky_Platba CHECK (PlatebniMetoda IN (
        N'Karta online', N'Bankovní převod', N'Dobírka', N'Apple Pay / Google Pay'
    ))
);
GO

-- 4. Tabulka PolozkyObjednavky (20 000 zaznamu)
CREATE TABLE dbo.PolozkyObjednavky (
    PolozkaID INT NOT NULL CONSTRAINT PK_PolozkyObjednavky PRIMARY KEY,
    ObjednavkaID INT NOT NULL,
    ProduktID INT NOT NULL,
    Mnozstvi INT NOT NULL CONSTRAINT CK_PolozkyObjednavky_Mnozstvi CHECK (Mnozstvi > 0),
    JednotkovaCena DECIMAL(10, 2) NOT NULL CONSTRAINT CK_PolozkyObjednavky_Cena CHECK (JednotkovaCena >= 0),
    CONSTRAINT FK_PolozkyObjednavky_Objednavky FOREIGN KEY (ObjednavkaID) REFERENCES dbo.Objednavky(ObjednavkaID),
    CONSTRAINT FK_PolozkyObjednavky_Produkty FOREIGN KEY (ProduktID) REFERENCES dbo.Produkty(ProduktID),
    CONSTRAINT UQ_PolozkyObjednavky_ObjednavkaProdukt UNIQUE (ObjednavkaID, ProduktID)
);
GO

-- 5. Analyticke indexy nad cizimi klici a datem objednavky
CREATE NONCLUSTERED INDEX IX_Objednavky_ZakaznikID ON dbo.Objednavky(ZakaznikID);
CREATE NONCLUSTERED INDEX IX_Objednavky_DatumObjednavky ON dbo.Objednavky(DatumObjednavky);
CREATE NONCLUSTERED INDEX IX_PolozkyObjednavky_ObjednavkaID ON dbo.PolozkyObjednavky(ObjednavkaID);
CREATE NONCLUSTERED INDEX IX_PolozkyObjednavky_ProduktID ON dbo.PolozkyObjednavky(ProduktID);
GO
