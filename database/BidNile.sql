CREATE DATABASE BidNile

USE BidNile
go
/*
-- First Schema
CREATE SCHEMA Geo
go
-- Second Schema
CREATE SCHEMA Accounts
go
-- Third Schema
CREATE SCHEMA Catalogue
go
-- Fourth Schema
CREATE SCHEMA Auctions
go

select DB_NAME()

-- CREATING GEO SCHEMA TABLES 

CREATE TABLE Geo.Country(
	Code CHAR(2) PRIMARY KEY,
	Name NVARCHAR(60) NOT NULL ,

	CONSTRAINT UQ_Country_Name UNIQUE (Name),
	CONSTRAINT CK_Country_Name CHECK (Name IN ('EG','SA','AE'))
);

CREATE TABLE Geo.City(
	Id INT PRIMARY KEY IDENTITY(1,1),
	Name NVARCHAR(60) NOT NULL,
	CountryCode CHAR(2) NOT NULL,

	CONSTRAINT UQ_City_Name_CountryCode UNIQUE (Name , CountryCode)
);

go
*/



-- CREATING Accounts SCHEMA TABLES

/*

CREATE TABLE Accounts.Member(
	Id UNIQUEIDENTIFIER PRIMARY KEY
		CONSTRAINT DF_Member_Id DEFAULT NEWID(),
	Name NVARCHAR(100) NOT NULL,
	Email Varchar(254) NOT NULL,
	Phone VARCHAR(16) NOT NULL,
	NationalIdOrPassport NVARCHAR(20) NOT NULL,
	BirthDate Date NOT NULL,
	IsVerified BIT NOT NULL CONSTRAINT DF_Member_IsVerified DEFAULT 0, 
	CreatedAt DATETIME2(3) CONSTRAINT DF_Member_CreatedAt DEFAULT SYSDATETIME(),
	InvitedBy UNIQUEIDENTIFIER NULL ,
	CityId INT NOT NULL

	CONSTRAINT UQ_Member_Email UNIQUE(Email),
	CONSTRAINT UQ_Member_IdOrPassport UNIQUE(NationalIdOrPassport),
	CONSTRAINT CK_Member_BirthDate CHECK(BirthDate <= DATEADD(YEAR, -18, CAST(GETDATE() AS DATE)) ),  -- ai help

);


CREATE TABLE Accounts.Employee(

	MemberId UNIQUEIDENTIFIER NOT NULL,
	WareHouseId INT NOT NULL,
	
	CONSTRAINT PK_Employee PRIMARY KEY(MemberId)

);


CREATE TABLE Accounts.Wallet(

	Id INT IDENTITY(1,1) NOT NULL,
	Balance DECIMAL(12,2) NOT NULL,
	HeldAmount DECIMAL(12,2) NOT NULL,
	CurrencyCode CHAR(3) NOT NULL CONSTRAINT DF_Wallet_CurrencyCode DEFAULT 'EGP',
	MemberId UNIQUEIDENTIFIER NOT NULL ,
	UpdatedAT DATETIME2(3) NOT NULL CONSTRAINT DF_Wallet_UpdatedAt DEFAULT SYSDATETIME(),


		CONSTRAINT PK_Wallet PRIMARY KEY(Id),
		CONSTRAINT CK_Wallet_Balance CHECK(Balance >= 0),
		CONSTRAINT CK_Wallet_HeldAmount CHECK(HeldAmount >=0 AND HeldAmount <= Balance),
		CONSTRAINT UQ_Wallet_MemberId UNIQUE(MemberId)
);

*/


-- CREATING Catalogue SCHEMA TABLES

/*
CREATE TABLE Catalogue.Warehouse
(
    Id INT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(80) NOT NULL,
    CapacityOfItems INT NOT NULL,
    CityId INT NOT NULL,
    Latitude DECIMAL(9,6) NOT NULL,
    Longitude DECIMAL(9,6) NOT NULL,
    ManagerId UNIQUEIDENTIFIER NOT NULL,
    ManagedSince DATE NOT NULL,

    CONSTRAINT PK_Warehouse PRIMARY KEY (Id),
    CONSTRAINT UQ_Warehouse_Name UNIQUE (Name),
    CONSTRAINT UQ_Warehouse_ManagerId UNIQUE (ManagerId), 
    CONSTRAINT CK_Warehouse_Capacity CHECK (CapacityOfItems > 0),
    CONSTRAINT CK_Warehouse_Latitude CHECK (Latitude BETWEEN -90 AND 90),
    CONSTRAINT CK_Warehouse_Longitude CHECK (Longitude BETWEEN -180 AND 180)
);


CREATE TABLE Catalogue.Category
(
    Id INT IDENTITY(1,1) NOT NULL,
    Code INT NOT NULL,
    EnglishName VARCHAR(50) NOT NULL,
    ArabicName NVARCHAR(50) NOT NULL,
    CommissionRate DECIMAL(4,1) NOT NULL,
    MasterCategoryId INT NULL,

    CONSTRAINT PK_Category PRIMARY KEY (Id),
    CONSTRAINT UQ_Category_Code UNIQUE (Code),
    CONSTRAINT UQ_Category_NameEn UNIQUE (EnglishName),
    CONSTRAINT UQ_Category_NameAr UNIQUE (ArabicName),
    CONSTRAINT CK_Category_CommissionRate CHECK (CommissionRate BETWEEN 0 AND 30)
);


CREATE TABLE Catalogue.Item
(
    Id INT IDENTITY(1,1) NOT NULL,
    Title NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    Score TINYINT NOT NULL,
    Specification NVARCHAR(MAX) NOT NULL,
    CategoryId INT NOT NULL,
    WarehouseId INT NULL, -- could be listed before arriving warehouse
    SellerId UNIQUEIDENTIFIER NOT NULL,
    InspectorId UNIQUEIDENTIFIER NULL,
    ListedAt DATETIME2 NOT NULL
        CONSTRAINT DF_Item_ListedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Item PRIMARY KEY (Id),
    CONSTRAINT CK_Item_Score CHECK (Score BETWEEN 1 AND 10),
    CONSTRAINT CK_Item_Seller_Inspector CHECK (InspectorId IS NULL OR InspectorId <> SellerId),

);


CREATE TABLE Catalogue.Photo
(
    Id INT IDENTITY(1,1) NOT NULL,
    Url VARCHAR(500) NOT NULL,
    Position TINYINT NOT NULL,
    IsMainPhoto BIT NOT NULL 
        CONSTRAINT DF_Photo_IsMainPhoto DEFAULT 0,
    ItemId INT NOT NULL,

    CONSTRAINT PK_Photo PRIMARY KEY (Id),
    CONSTRAINT UQ_Photo_ItemId_Position UNIQUE (ItemId, Position),
    CONSTRAINT CK_Photo_Position CHECK (Position BETWEEN 1 AND 20)
   
);

*/


-- CREATING Auctions SCHEMA TABLES

/*
CREATE TABLE Auctions.Auction
(
    Id INT IDENTITY(1,1) NOT NULL,
    ItemId INT NOT NULL,
    StartingPrice DECIMAL(12,2) NOT NULL,
    ReservePrice DECIMAL(12,2) NULL,
    BidIncrement DECIMAL(12,2) NOT NULL,
    StartTime DATETIME2 NOT NULL,
    EndTime DATETIME2 NOT NULL,
    Status VARCHAR(20) NOT NULL 
         CONSTRAINT DF_Auction_Status DEFAULT 'Draft',

    CONSTRAINT PK_Auction PRIMARY KEY (Id),
    CONSTRAINT CK_Auction_Status CHECK (Status IN ('Draft', 'Live', 'Ended', 'Canceled')),
    CONSTRAINT CK_Auction_StartingPrice CHECK (StartingPrice > 0),
    CONSTRAINT CK_Auction_ReservePrice CHECK (ReservePrice IS NULL OR ReservePrice >= StartingPrice),
    CONSTRAINT CK_Auction_BidIncrement CHECK (BidIncrement > 0),
    CONSTRAINT CK_Auction_Dates CHECK (EndTime > StartTime)
);



CREATE TABLE Auctions.Bid
(
    Id BIGINT IDENTITY(1,1) NOT NULL,
    AuctionId INT NOT NULL,
    MemberId UNIQUEIDENTIFIER NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    IpAddress VARCHAR(45) NOT NULL,
    PlacedAt DATETIME2(3) NOT NULL
         CONSTRAINT DF_Bid_PlacedAt DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Bid PRIMARY KEY (Id),
    CONSTRAINT CK_Bid_Amount CHECK (Amount > 0),
    CONSTRAINT UQ_Bid_AuctionId_Amount UNIQUE (AuctionId, Amount)
);



CREATE TABLE Auctions.AuctionFollow
(
    MemberId UNIQUEIDENTIFIER NOT NULL,
    AuctionId INT NOT NULL,
    StartingFollowDate DATETIME2 NOT NULL
         CONSTRAINT DF_AuctionFollow_StartingFollowDate DEFAULT SYSDATETIME(),

    CONSTRAINT PK_AuctionFollow PRIMARY KEY (MemberId, AuctionId),

);


*/


------------------------- TASK 3 ----------------------
-- 3.1
ALTER TABLE Geo.City
ADD CONSTRAINT FK_City_Country FOREIGN KEY (CountryCode) REFERENCES Geo.Country(Code);

ALTER TABLE Accounts.Member
ADD CONSTRAINT FK_Member_City FOREIGN KEY (CityId) REFERENCES Geo.City(Id),
    CONSTRAINT FK_Member_InvitedBy FOREIGN KEY (InvitedBy) REFERENCES Accounts.Member(Id);

ALTER TABLE Accounts.Employee
ADD CONSTRAINT FK_Employee_Member FOREIGN KEY (MemberId) REFERENCES Accounts.Member(Id),
    CONSTRAINT FK_Employee_Warehouse FOREIGN KEY (WareHouseId) REFERENCES Catalogue.Warehouse(Id);

ALTER TABLE Accounts.Wallet
ADD CONSTRAINT FK_Wallet_Member FOREIGN KEY (MemberId) REFERENCES Accounts.Member(Id);


ALTER TABLE Catalogue.Warehouse
ADD CONSTRAINT FK_Warehouse_City FOREIGN KEY (CityId) REFERENCES Geo.City(Id),
    CONSTRAINT FK_Warehouse_Manager FOREIGN KEY (ManagerId) REFERENCES Accounts.Member(Id);

ALTER TABLE Catalogue.Category
ADD CONSTRAINT FK_Category_MasterCategory FOREIGN KEY (MasterCategoryId) REFERENCES Catalogue.Category(Id);

ALTER TABLE Catalogue.Item
ADD CONSTRAINT FK_Item_Category FOREIGN KEY (CategoryId) REFERENCES Catalogue.Category(Id),
    CONSTRAINT FK_Item_Warehouse FOREIGN KEY (WarehouseId) REFERENCES Catalogue.Warehouse(Id),
    CONSTRAINT FK_Item_Seller FOREIGN KEY (SellerId) REFERENCES Accounts.Member(Id),
    CONSTRAINT FK_Item_Inspector FOREIGN KEY (InspectorId) REFERENCES Accounts.Member(Id);

ALTER TABLE Catalogue.Photo
ADD CONSTRAINT FK_Photo_Item FOREIGN KEY (ItemId) REFERENCES Catalogue.Item(Id) ON DELETE CASCADE;

ALTER TABLE Auctions.Auction
ADD CONSTRAINT FK_Auction_Item FOREIGN KEY (ItemId) REFERENCES Catalogue.Item(Id);

ALTER TABLE Auctions.Bid
ADD CONSTRAINT FK_Bid_Auction FOREIGN KEY (AuctionId) REFERENCES Auctions.Auction(Id),
    CONSTRAINT FK_Bid_Member FOREIGN KEY (MemberId) REFERENCES Accounts.Member(Id);

ALTER TABLE Auctions.AuctionFollow
ADD CONSTRAINT FK_AuctionFollow_Member FOREIGN KEY (MemberId) REFERENCES Accounts.Member(Id),
    CONSTRAINT FK_AuctionFollow_Auction FOREIGN KEY (AuctionId) REFERENCES Auctions.Auction(Id);



-- 3.2
ALTER TABLE Accounts.Member
ADD PreferredLanguage CHAR(2) NOT NULL
    CONSTRAINT DF_Member_PreferredLanguage DEFAULT 'ar'
    CONSTRAINT CK_Member_PreferredLanguage CHECK(PreferredLanguage IN ('ar' , 'en'));


-- 3.3
ALTER TABLE Catalogue.Item
ADD IsFeatured BIT NOT NULL
    CONSTRAINT DF_Item_IsFeatured DEFAULT 0;


-- 3.4
    EXEC sys.sp_rename
    @objname = N'Auctions.Bid.IpAddress',
    @newname = N'DeviceIp',
    @objtype = N'COLUMN';

    -- 1. deleting related check constraint
    ALTER TABLE Catalogue.Warehouse
    DROP CONSTRAINT CK_Warehouse_Capacity;

    -- 2. Renaming
    EXEC sys.sp_rename
        @objname = N'Catalogue.Warehouse.CapacityOfItems',
        @newname = N'MaxItems',
        @objtype = N'COLUMN';

    -- 3. Adding the check constraint again with the new column name
    ALTER TABLE Catalogue.Warehouse
    ADD CONSTRAINT CK_Warehouse_MaxItems CHECK (MaxItems > 0);


-- 3.5
ALTER TABLE Accounts.Member
ALTER COLUMN Name NVARCHAR(150) NOT NULL;


-- 3.6
ALTER TABLE Catalogue.Warehouse
DROP CONSTRAINT CK_Warehouse_MaxItems;

ALTER TABLE Catalogue.Warehouse
ALTER COLUMN MaxItems SMALLINT NOT NULL;

ALTER TABLE Catalogue.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems CHECK(MaxItems > 0 );



-- 3.7

ALTER TABLE Catalogue.Category
DROP CONSTRAINT CK_Category_CommissionRate;

ALTER TABLE Catalogue.Category
ADD CONSTRAINT CK_Category_CommissionRate CHECK (CommissionRate BETWEEN 0 AND 25);


-- 3.8

ALTER TABLE Auctions.Auction
DROP CONSTRAINT DF_Auction_Status,
    CONSTRAINT CK_Auction_Status;


ALTER TABLE Auctions.Auction
ADD CONSTRAINT CK_Auction_Status
    CHECK (Status IN ('Draft', 'PendingReview', 'Live', 'Ended', 'Canceled'));


ALTER TABLE Auctions.Auction
ADD CONSTRAINT DF_Auction_Status DEFAULT 'PendingReview' FOR Status;


-- 3.9
 -- we have to create the column first then adding the check constrains using
 -- table level constrains because we have used another column name in the check

ALTER TABLE Auctions.Auction
ADD BuyNowPrice DECIMAL(12,2) NULL;

ALTER TABLE Auctions.Auction
 ADD CONSTRAINT CK_Auction_BuyNowPrice
    CHECK (BuyNowPrice IS NULL OR BuyNowPrice > StartingPrice);


-- 3.10
ALTER TABLE Accounts.Member
ADD CONSTRAINT UQ_Member_Phone UNIQUE(Phone);

-- 3.11
ALTER TABLE Accounts.Member
ADD VerifiedAt DATETIME2(3) NULL;

ALTER TABLE Accounts.Member
DROP CONSTRAINT DF_Member_IsVerified;

ALTER TABLE Accounts.Member
DROP COLUMN IsVerified;


-- 3.12
 -- fIRST CREATING SCHEMA
 go
  CREATE SCHEMA Marketing
  go

  ALTER SCHEMA Marketing TRANSFER Auctions.AuctionFollow








