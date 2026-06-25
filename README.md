# Bash Billing System

A simple Shop Billing and Inventory Management System developed using Bash scripting and text-file-based storage.

The project simulates a small retail shop where customers can purchase products and the shop owner can manage inventory, bills, and sales reports.

---

# Project Modules

The system is divided into two scripts:

## customer.sh

This script is used by customers to purchase products from the shop.

### Features

* Customer ID validation
* New customer registration
* Product search
* View product list 
* Purchase multiple products in a single bill
* Bill preview
* Edit quantity
* Remove product
* Automatic bill generation
* Bill history storage
* Automatic stock deduction after purchase

### Workflow

1. Customer enters Customer ID.
2. System validates whether the customer exists.
3. Customer selects products and quantities.
4. System checks stock availability.
5. Customer is asked to confirm bill
6. Customer can edit quantity and remove products
7. Bill is generated with the total amount.
8. Product stock is updated automatically.
9. Bill details are stored for future reference.

---

## owner.sh

This script is used by the shop owner to manage products and monitor sales.

### Features

* Add new products
* Update product price
* Restock existing products
* View product inventory
* View customer records
* Search bills
* View customer purchase history
* Generate low stock reports
* Generate sales reports

### Available Reports

#### Low Stock Report

Displays products whose stock quantity is below the configured threshold.

#### Sales Report

Provides:

* Today's sales
* All-time sales
* Sales for a specific date

#### Customer Purchase History

Displays all bills associated with a particular customer.

---

# Data Storage

The project uses plain text files as a lightweight database.

## ID Naming Convention

| Prefix | Description |
| ------ | ----------- |
| P001   | Product ID  |
| C001   | Customer ID |
| B001   | Bill ID     |

Examples:

```text
P001 → Product
C001 → Customer
B001 → Bill
```

---

# Data Files

## products.txt

Stores product inventory information.

### Format

```text
ProductID|ProductName|Price|Stock
```

### Example

```text
P001|Rice|50|100
P002|Sugar|45|80
P003|Oil|120|50
```

### Description

| Field       | Meaning                   |
| ----------- | ------------------------- |
| ProductID   | Unique product identifier |
| ProductName | Product name              |
| Price       | Price per unit            |
| Stock       | Available quantity        |

---

## customers.txt

Stores customer information.

### Format

```text
CustomerID|CustomerName|PhoneNumber|City
```

### Example

```text
C001|Ravi|9876543210|Chennai
C002|Kumar|9123456789|Madurai
```

### Description

| Field        | Meaning                    |
| ------------ | -------------------------- |
| CustomerID   | Unique customer identifier |
| CustomerName | Customer name              |
| PhoneNumber  | Contact number             |
| City         | Customer city              |

---

## bills.txt

Stores bill summary records.

### Format

```text
BillID|CustomerID|Date|GrandTotal
```

### Example

```text
B001|C001|2026-06-22|450
B002|C002|2026-06-22|320
```

### Description

| Field      | Meaning                |
| ---------- | ---------------------- |
| BillID     | Unique bill identifier |
| CustomerID | Customer who purchased |
| Date       | Billing date           |
| GrandTotal | Total bill amount      |

---

## bill_items.txt

Stores individual product entries for every bill.

### Format

```text
BillID|ProductID|ProductName|Price|Quantity|LineTotal
```

### Example

```text
B001|P001|Rice|50|5|250
B001|P002|Sugar|40|5|200
```

### Description

| Field       | Meaning                 |
| ----------- | ----------------------- |
| BillID      | Related bill identifier |
| ProductID   | Purchased product ID    |
| ProductName | Product name            |
| Price       | Price per unit          |
| Quantity    | Purchased quantity      |
| LineTotal   | Price × Quantity        |

---

# Setup

Create the required data files:

```bash
touch customers.txt
touch products.txt
touch bills.txt
touch bill_items.txt
```

Make the scripts executable:

```bash
chmod +x customer.sh owner.sh
```

---

# Running the Application

Run Customer Module:

```bash
./customer.sh
```

Run Owner Module:

```bash
./owner.sh
```

---

# Concepts Used

* Bash Functions
* While Loops
* Case Statements
* Conditional Statements
* File Handling
* grep
* awk
* cut
* Arithmetic Operations
* Billing System Design

---

