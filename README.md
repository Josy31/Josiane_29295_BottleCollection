# Beverage Distribution Empty Bottle Collection and Reconciliation System

NAMES: Akimanizanye Kayondo Josiane  
ID: 29295  
Course: INSY 8311 – Database Development with PL/SQL  
Instructor:Eric Maniraguha  
Project Domain: Logistics and Supply Chain  
Academic Year: 2026–2027  
Database Technology: Oracle Database and PL/SQL

1. Project Overview

The Beverage Distribution Empty Bottle Collection and Reconciliation System is an Oracle PL/SQL database project designed to help beverage distributors manage empty bottle collections from retailers, compare collected quantities with distribution records, identify shortages, and generate accurate reconciliation reports.

The system aims to improve accountability, reduce manual recording errors, and strengthen the management of returnable beverage bottles.

2. Problem Statement

Beverage distributors often experience difficulties tracking empty bottles returned by retailers. Manual recordkeeping can result in inaccurate collection records, missing bottles, duplicate transactions, and unresolved discrepancies between distributed and collected quantities.

These challenges can lead to financial losses, inefficient inventory management, and difficulties monitoring retailer accountability.

3. Project Objectives

Main Objective

To develop an Oracle PL/SQL database system that automates empty bottle collection tracking and reconciliation for beverage distributors.

Specific Objectives

1. Record beverage bottle deliveries to retailers.
2. Track empty bottles collected from retailers.
3. Automatically calculate outstanding bottle quantities.
4. Identify shortages and discrepancies between delivered and collected bottles.
5. Prevent duplicate collection records and invalid transactions.
6. Generate retailer collection and reconciliation reports.

4. Proposed Solution

The proposed system will use an Oracle relational database to store and manage bottle delivery and collection transactions.

PL/SQL procedures, functions, triggers, cursors, and exception handling will automate collection processing, validate transactions, calculate outstanding quantities, and support accurate reconciliation.

5. Data Source

Data Source Link: https://zenodo.org/records/21391977?utm_source=chatgpt.com

The project requires a real dataset related to beverage distribution, reusable packaging, bottle collection, or reverse logistics.

Potential sources include Kaggle, Zenodo, and other open-data repositories.

The selected dataset must contain several hundred records, permit educational use, and exclude personally identifiable information.

Where necessary, additional simulated bottle delivery and collection transactions will be used for testing and clearly identified as simulated data.

Dataset Link: To be added after verification.

6. Planned Database Tables

| Table Name | Description |
|---|---|
| RETAILERS | Stores retailer identification and location information |
| BOTTLE_TYPES | Stores bottle categories and descriptions |
| DELIVERIES | Records bottles delivered to retailers |
| COLLECTIONS | Records empty bottles collected from retailers |
| RECONCILIATIONS | Stores reconciliation results and discrepancies |
| AUDIT_LOG | Records important database activities |

7. Planned PL/SQL Features

Stored Procedures
- Register bottle deliveries.
- Record empty bottle collections.
- Perform bottle reconciliation.

Functions
- Calculate outstanding bottle quantities.
- Calculate bottle shortages.
- Determine retailer collection performance.

Triggers
- Prevent invalid collection quantities.
- Record changes to important transactions.
- Support database auditing.

Cursors
- Process retailer collection records.
- Generate reconciliation summaries.

Packages
- Organize bottle delivery, collection, and reconciliation operations.

Exception Handling
- Handle invalid quantities.
- Prevent duplicate transaction entries.
- Detect missing retailer or bottle records.

8. Planned Innovation

Innovation Type: User Interface

Proposed Tool: Oracle APEX

The project will include a simple Oracle APEX interface connected to the Oracle database.

The interface will allow authorized users to register deliveries, record empty bottle collections, view outstanding quantities, and access reconciliation reports.

PL/SQL procedures and triggers will enforce the business rules, while Oracle APEX will provide an interactive interface for users.

9. Expected Results

The completed system is expected to:

- Improve the accuracy of bottle collection records.
- Reduce duplicate and invalid transactions.
- Automatically identify outstanding bottles and shortages.
- Improve reconciliation between deliveries and collections.
- Support accurate reporting and retailer accountability.

 Phase I : Business Process Modeling

This phase models empty bottle collection from retailers, warehouse verification, discrepancy investigation, and bottle balance updates.

Modeling tool: draw.io

Published business process diagram(https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Empty_Bottle_Collection.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22IyPJwPXVOLAfxLtGGg_C%22%3E7V1Zd9o4G%2F41nDNzQY8XbMJlWNL0a9pQSNrp1RxhC9DEWK4tAvTXj2RLeMWAkQlhvt7UFrIsv5ued5HS0HuL9UcfePMv2IZOQ1PsdUPvNzRNVXSN%2FsdaNlFLu9WKGmY%2BsnmnuGGMfkPxJG9dIhsGqY4EY4cgL91oYdeFFkm1Ad%2FHq3S3KXbSb%2FXADOYaxhZw8q0%2FkE3mUeuN1o7b7yGazcWbVbMT%2FbIAojP%2FkmAObLxKNOmDht7zMSbR1WLdgw4jnqBL9Nzdjl%2B3E%2FOhSw55wB4NPr8O%2Bs%2F3wV%2Ffhtq3vjWZDpsFo%2FCmgGwEDYIVWjjApXdda44c%2BwFs8JL1DgiwXsRd14cBZd9QDKVmmr4AJhQKbaWP%2BYSzWmMNc%2Byj39glwOE94oYxewUfLZrYK3CWfGKDhUc2tKmLCaGT1ZQedhwqBQi7vC%2F0CVwnvouT5iPEC0h89uw8yT29w5m1inmtai3eyAfS%2Ba2QaH4LuKTNtmPHzKAXnB%2FFvIHf742n2%2FW6P%2FwM75zf7vJj8L%2BmqkcDQzsnojG3yrga4KVvwZI33ORYzd415rfYJ3M8wy5wBnFr18dL14Y2Z1Tc5wFjj%2FPpH0jIhvMXLAlmDCULh%2F9qwylYOuQBTKDTpcydhSNSzmGf9oj0seuwX4fAtpE7C1%2BlKa2tBFDxmUFSRjklJyrFzPehAwh6TZOXs1n5oCimsZu34Wi3vg82iQ4eRi4JEi8bsoZ40I6RFh5VySjtcf3pRTSDWMq2X3eC4Jl1C55g0PuRPPrd%2FuYvPlB485P9%2BsEQt31h3aK7Db87VGJbUiRWNQxTssSqimGkRbBt7BbB3ONGO%2F20pmTMZUQa%2FlTGYkqQZV2tXZbfxIpu5TEhgj9TElgsj2ewvpp5hOhKXzUF4OSAEEwEU5Q830slJsPPkGJpHgAHzVx6bdEBISVfl8ENRLHjLf9hgWw7YjfDQXwqjAtc6ejgRrdh9GkLcufQR%2BQJrgV2Op1TCWPy9fFgQFRmYZp0UWyZGXuwx%2BDEJkF0wdNpAOvR9tpXLk17W21Prz7avuXnDOquG2%2Bq7jd1c1w33htWOZRx7VMwxymcLOSHdiTfCv3TnGuZ%2B8Tx83Aw%2Bv5p%2FDg62CLudRG1TtpD1CS4hJ3O7PFp5MyWf%2Fd%2Bz3986zY%2F3z00xcDHS7swWwlpL3yDcDrfs7QXf1jnTMJdStaD%2BRSTPyYuo9RqjggceyBk4soHXpqQvPOQYgk6cQZKiiMnn9xXGBA0A4SFTWwUWD70gGsxiiwDRmCGoOJgigJcOySWBZFHoivs29RvUCiEGTEMU0WbzIJwi5HWpXbaATZatelW5XDLwbrVuVLdEqDo%2FCtJ8XSMw12AUlG4Khfg52AszwcQUfxzo%2F5Cdun1r4pvorm7UH%2BdoB%2BuEdm%2Bkl4n3kjv4heym90xrmKtOmYFjkNasgNarUz4vpUKZ%2B3r3mnLDcAWC%2FQRMYxSjbgqAyYphkFFShX6%2FLYhjFJTUwUpzvFisgz2o8RgDjz4yQ2QDXcBxH4KElLeY%2BeV2bK7SjhPVQuAnpoGejdpRTM7dQE9tXLI4E1iP3VkLdrHpy1K3Jrj8YPekp1YM7Jm3SxPrGX7q8qeTFzWETn6AePmqLyJUvw9W4JEmCWXN9k7DTMbnJCXgCn1DS7F8731PB%2B%2FwnB19f3Ivw2SDi51axuaCRZsfHcSeOEgkQVcis50yXuW6fOaaVOYybjd1Ofztiszh46OvAAWLCz0Grr2mLDYgt6dIscRxiogPn6B%2FC7PmkrkbOXJmanXUJWs5ta2tOi1xxC0q40htI9YSuTVY2REQ4CSWuG9dgLEq8MkfgH%2BC21JQz6P6nAUB4wsIwgC5hCEJXQOXjWX3tntYEeGHSwk9KHR2RNzDz9uR4P7x%2BfxgDb3Hgajz5UIV5iC0Ntp0umqBFoVpo0EdDvexomo2r6MW%2Bvd4ey8jSv%2BsJOqfKQZvQwibHXKgWx593pK0IQIHCxTNZvIHu1HtrYQuYHHio01xYYOZZMPWeskrEJl8HDCuEE2FArJMowZX1nLsEQtcadOU%2FZ27creulZlN2Ur%2B2mcbF2WRo24p6Ws6ITmeBnARjK%2FGCmaDRaUFezq1xK4BBEEufvVkwk7MtqVKfA2siWL8njSqV27zGvVrpvL0i7zsrSrhxdsKjvVa4Wo8IcJhinyF6GGpdL926R%2BNhByHo2rz0GvXeGuYE9FsdP6VvpWOBsOS6onyAq59L7zY2GC33TYViwbvdLLGQm7RU0TP9tCCZ%2Fqd6Bq782tqSldbl5Ucq1ypcB%2FXv87F6X%2FqnaiAdixA%2Bl9WwB5Vf5au3O5Vf5Cx6qALYkp8m9JlyTyV6g42kgkiRaAWAxkhUlzCThqm8dIAiklDaQyWU3zpi4gVTmHXmBIy%2FDG1dlR6SHA0xKA1TWpDrflDlFuMeYUVh8vPTuqV56I%2Fd4T4ADXgnWkZMsVq76UbPUwzfvJyGYiylLyOmWg5VLEW1QXiGgWoxwlvIhzNbKV%2BLLjXBmZ1rI1JjICXYX0PVSoT8yv9R4fHga9J6lbezJ5NSkraiGqqRwLFAH0vRuV3%2F%2BKWnaKxYVEAo%2FlWpH9PhqbgigfpfenaM24JcmS63l90NPqoKqZ7f11JaIOhfx5stZiyb%2BjADFnZwQJQA5kNnwaWvItNLFOO4qmwHxnNhnepClf3zE09Ruma00Bqhdmmg5dhs%2BkRNaOpHqNifRyHVLLypJP26ZeOfFwsBJdQeCx9MSFC1EinTOk%2BvkiV5t7kBR61M1WSivfKoNQqmZVbKjE2OOtGxZ8WRb0IhFMWs2qu3QOcBkzm3S2cFC6mgmtv5S1ipGV581YzIQVxkZ5s20dS8SMfLFKuIZtYWG0mDHP3ory6yIVlx71POudLjY6y7eSh24sOBP7nnxA4QVd4FKKQlezVIHEWXRGSrFeIS0PNU0nRllGg6fbTw8DmUGWjJhuTz2UD4ELVukyWtZvVopsypCu5zBc0MQJp7HMRm5m0rs8rwkx09JcWzisVfngPsG6vUd5XWttnP5mufpSOl%2BKzo1YFRzbAZjb5AfXHrWCQCRwI1VzceMM0ZxtRZxYmmtDVuI8s0thB69BzMImvuvIenHxygmNQL5EUWbCbw8%2FWrUVAQttrcCPS8n47Y8TZ%2FOnpRvAT1s3aj81W2Dbq1s3xKabS6lNkHmYZ%2Bne9Os%2F1icvAbvLQc7B79HIvv%2BF0T%2Fu5usQP3rw%2B9cvh%2F0tAhIGsJLkLFqGUkau72I3awV50xERthTXC%2FQkUXibmK%2F5a8n%2BvkOXTbvJ33ZLezhwyktxeYdscW7gAbdwpMmW800r%2Bhg2Hgn9W065brRUit8cZqibNvBf%2FmhQuxz%2Ba2i98AP8P5rNGWxGXaJnwl9ox2n4788%2FS6c5xcxN4W08phG%2B1PJhWKvDBgtAeN4CYGAKrhqJUxaE55IaJuHQhEQor1r%2BP93FXo3wpSOqigi%2BcspTbBVQkxFCWxSQaD%2F39ujGCyR%2F0UwunSUch4YveOYlaiHx58ANYWs4%2FVIGFFH60j875z7tk5sdUrZLnPY27d%2FRcNI%2Bhz3%2BgqZrH4wUxjX0D%2B1sPrFCVp7exn8UKEpbxH9aSR%2F8Cw%3D%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E#%7B%22pageId%22%3A%22IyPJwPXVOLAfxLtGGg_C%22%7D)

[Download the diagram PDF](docs/business_process/business_process_diagram.pdf)

[Read the process explanation](docs/business_process/business_process_explanation.pdf)

10. Future Improvements

Future improvements may include barcode scanning, automated shortage notifications, mobile collection recording, and integration with distributor inventory management systems.



