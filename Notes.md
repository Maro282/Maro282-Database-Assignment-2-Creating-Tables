# BidNile Database Design & Implementation Notes

## 1. Schemas, Tables

We have **4 core schemas** and later expanded with a 5th schema Marketing in Task 3.12

Schema : 
 1- Geo 
	 Country / City

2 - Accounts
	Member / Employee / Wallet

3 - Catalogue
		Warehouse / Category / Item / Photo

4 - Auctions
	 Auction / Bid / AuctionFollow (before adding  Marketing schema )

5 - Marketing 
		AuctionFollow


---

## 2. Relationship Types in BidNile & How They Were Mapped

I have drawn the ERD for the business, clarifying all relationships 

---

## 3. Why GUID for members and BIGINT for bids? Why FLOAT for GPS but DECIMAL for money? Why DATETIMEOFFSET for auctions?

Why GUID ? 
Allows globally unique ID generation across distributed services

Why BIGINT ?
Bidding is a high frequency write operation ,  active auctions generate large volumes of bids over time

Why FLOAT ? 
GPS coordinates (Latitude, Longitude) represent continuous spatial measurements where tiny floating-point approximations are acceptable 


Why Decimal ? 
FLOAT cannot represent values like 0.10 or 0.20 exactly, causing rounding drift in financial balances and bids—so `DECIMAL(12,2)` is mandatory.

Why DateTimeOffset ?
Auctions operate across multiple countries/time zones

---

## 4. Why the Circular Relationship Cannot Be Created Inside `CREATE TABLE`

In SQL Server, a `FOREIGN KEY` constraint inside a `CREATE TABLE` statement requires the referenced parent table (and its candidate key) to **already exist** in the database catalog at the moment the statement executes.

In a circular dependency (such as `Accounts.Member` ↔ `Catalogue.Warehouse` ↔ `Accounts.Employee`):
1. If you create `Catalogue.Warehouse` first with `FOREIGN KEY (ManagerId) REFERENCES Accounts.Member(Id)`, SQL Server fails because `Accounts.Member` does not exist yet.
2. If you create `Accounts.Member` (and `Accounts.Employee`) first with `FOREIGN KEY (WareHouseId) REFERENCES Catalogue.Warehouse(Id)`, SQL Server fails because `Catalogue.Warehouse` does not exist yet.

**Solution:** Create all tables first without cross-table foreign keys, then apply the `FOREIGN KEY` constraints afterward using `ALTER TABLE ... ADD CONSTRAINT` (as done in Task 3.1).

---

## 5. Table Insertion Order 

I Couldn't insert any data with the wizard due to some errors when copying data not in the configurations of the process itself


---

## 6. Errors in Tasks 3.6 and 3.11 & How They Were Fixed

* **Task 3.6 Error (Changing `Catalogue.Warehouse.MaxItems` from `INT` to `SMALLINT`):**
  * **Error:** SQL Server blocked `ALTER TABLE Catalogue.Warehouse ALTER COLUMN MaxItems SMALLINT NOT NULL` because `MaxItems` had an active dependency on the `CHECK` constraint `CK_Warehouse_MaxItems` (`MaxItems > 0`).
  * **Fix:** Dropped `CK_Warehouse_MaxItems` first, altered the column data type to `SMALLINT NOT NULL`, and re-created `CK_Warehouse_MaxItems CHECK (MaxItems > 0)`.

* **Task 3.11 Error (Dropping `Accounts.Member.IsVerified`):**
  * **Error:** SQL Server blocked `ALTER TABLE Accounts.Member DROP COLUMN IsVerified` (`Msg 5074` / dependency error) because the column was bound to the `DEFAULT` constraint `DF_Member_IsVerified` (`DEFAULT 0`).
  * **Fix:** Added the new `VerifiedAt DATETIME2(3) NULL` column, explicitly dropped `DF_Member_IsVerified` using `ALTER TABLE Accounts.Member DROP CONSTRAINT DF_Member_IsVerified`, and then dropped the `IsVerified` column.

