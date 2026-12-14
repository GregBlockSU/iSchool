USE [northwind];
go

/* 1. List the customer contact names and titles sorted by company name. */
SELECT	[CompanyName], [ContactName], [ContactTitle]
FROM	[dbo].[Customers]
ORDER	BY [CompanyName];
/* 2. Factoring in discounts, what is total amount of product sold? */

SELECT	[AmountSold] = SUM([UnitPrice] * [Quantity] * (1 - [Discount]))
FROM	[dbo].[Order Details];

/* 3. Provide a list of product category names with counts of products in each category. */
SELECT	CAT.[CategoryName], [ProductCount] = COUNT(PRO.[ProductID])
FROM	[dbo].[Categories] AS CAT
INNER	JOIN [dbo].[Products] AS PRO ON CAT.[CategoryID] = PRO.[CategoryID]
GROUP	BY CAT.[CategoryName]
ORDER	BY CAT.[CategoryName];

/* 4. Select a specific customer and display that customer’s orders with total amount of product sold for each order. */
SELECT	CUS.[CompanyName], ORD.[OrderID], DTL.[ProductId], [TotalUnits] = SUM([Quantity])
FROM	[dbo].[Customers] AS CUS
INNER	JOIN [dbo].[Orders] AS ORD ON ORD.[CustomerID] = CUS.[CustomerID]
INNER	JOIN [dbo].[Order Details] AS DTL ON DTL.[OrderID] = ORD.[OrderID]
WHERE	CUS.[CustomerID] = (SELECT MIN([CustomerId]) FROM [dbo].[Orders])
GROUP	BY CUS.[CompanyName], ORD.[OrderID], DTL.[ProductId]
ORDER	BY ORD.[OrderID], DTL.[ProductID];

-- use a CTE to expand all IDs to names
WITH OrderDetails
AS
(
	SELECT	ORD.[CustomerID], ORD.[OrderID], DTL.[ProductId], [UnitQuantity] = SUM(DTL.[Quantity])
	FROM	[dbo].[Orders] AS ORD
	INNER	JOIN [dbo].[Order Details] AS DTL ON DTL.[OrderID] = ORD.[OrderID]
	WHERE	ORD.[CustomerID] = (SELECT MIN([CustomerId]) FROM [dbo].[Orders])
	GROUP	BY ORD.[CustomerID], ORD.[OrderID], DTL.[ProductId]
)
SELECT	CUS.[CompanyName], ORD.[OrderDate], PRO.[ProductName], DTL.[UnitQuantity]
FROM	OrderDetails AS DTL
INNER	JOIN [dbo].[Customers] AS CUS ON CUS.[CustomerID] = DTL.[CustomerID]
INNER	JOIN [dbo].[Orders] AS ORD ON ORD.[OrderID] = DTL.[OrderID]
INNER	JOIN [dbo].[Products] AS PRO ON PRO.[ProductID] = DTL.[ProductID]
ORDER	BY ORD.[OrderDate], PRO.[ProductName];

/* 5. Select a specific employee and each order, how it was shipped (shipvia) company who shipped it, and the total number of days elapsed from order date to shipped date. */
SELECT	EMP.[LastName], EMP.[FirstName], [OrderID], SHIP.[CompanyName], [ShippingDays] = DATEDIFF(day, [OrderDate], [ShippedDate])
FROM	[dbo].[Orders] AS ORD
INNER	JOIN [dbo].[Shippers] AS SHIP ON SHIP.[ShipperID] = ORD.[ShipVia]
INNER	JOIN [dbo].[Employees] AS EMP ON EMP.[EmployeeID] = ORD.[EmployeeID]
WHERE	ORD.[EmployeeID] = (SELECT	MIN([EmployeeID]) FROM [dbo].[Orders]) AND
		ORD.[ShippedDate] IS NOT NULL
ORDER	BY [OrderID];