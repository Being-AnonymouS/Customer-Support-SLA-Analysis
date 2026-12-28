# Setup

## 1. Google Sheets

Upload Support Tickets.xlsx to Google Drive. Open with Google Sheets and choose File > Save as Google Sheets if it opens in Office editing mode. The four prepared tabs are Summary, Tickets, Raw Data and Targets.

- Raw Data preserves all 303 source records. Try selecting B5:H308 and creating a filter to inspect the fields.
- Tickets contains 300 cleaned records. The clean snapshot is provided already; Python independently performs the cleaning.
- Targets has the priority-to-SLA-hours lookup.
- Summary calculates ticket counts, average resolution hours, and compliance by team.

Try these existing formulas in the workbook:

| Cell | Formula | Purpose |
|---|---|---|
| Tickets!I6 | `=VLOOKUP(E6,Targets!$B$6:$C$8,2,FALSE)` | Find SLA target for the priority |
| Tickets!J6 | `=IF(F6="Open","Open",IF(H6<=I6,"Met","Missed"))` | Classify ticket outcome |
| Summary!C11 | `=COUNTIF(Tickets!F6:F305,"Open")` | Count open tickets |
| Summary!C13 | `=IFERROR(C12/C10,"n.a.")` | Divide compliant tickets by resolved count |
| Summary!C14 | `=AVERAGEIF(Tickets!F6:F305,"Resolved",Tickets!H6:H305)` | Average resolved-ticket hours |

The report uses live formulas over the included 300-ticket range. For a native Google Sheets pivot, select Tickets!B5:J305, choose Insert > Pivot table > New sheet, add Team under Rows, Status under Columns, and Ticket ID under Values summarized by COUNTA. You will get open and resolved counts by team. The workbook already has a formula-based team summary (not a native pivot).

Editable Targets are for experimenting. Restore 8, 24 and 48 to match the notebook and SQL. If adding rows, extend formulas and summary ranges.

## 2. Python

Open Support Analysis.ipynb from the extracted folder so relative Data paths work. Use your existing Jupyter installation. If needed, install the two libraries in the notebook environment:

```bash
pip install pandas numpy
```

Choose Run All. The notebook displays the cleaning checks, compliance, team performance and monthly volumes. It regenerates Data/Cleaned Tickets.csv. Original data stays unchanged.

The cleaning rules remove exact duplicates, standardize case and spaces, fill missing channel values with Unknown, and preserve blank resolution hours on open tickets. SLA targets are a dictionary; NumPy's where separates open, met and missed tickets. Groupby calculates team and monthly summaries.

## 3. SQL

Open MySQL Workbench, connect to your local MySQL 8+ server, open Support Database.sql, and execute the full file using the lightning button. It creates a database named customer_support, inserts 300 clean tickets, and creates the support_metrics view. It replaces only the project tables and view if rerun.

Then open Support Analysis.sql and run the queries individually or all at once.

- tickets: ticket_id is the primary key.
- sla_targets: priority is the primary key; tickets.priority references it.
- support_metrics: joins the tables and calculates the SLA result using CASE WHEN.
- View the CTE query to see the number of missed tickets and missed percentage for each team.

Expected checks:
```sql
SELECT COUNT(*) FROM tickets; -- 300
SELECT status, COUNT(*) FROM tickets GROUP BY status; -- Open 40, Resolved 260
```

SQL statements are included with the original sample inserts, so no manual CSV import or Python/MySQL connector is needed. The query logic was executed and checked in SQLite during preparation; the MySQL-specific database setup still needs to be run in Workbench.

## 4. Metabase

Start your existing Metabase JAR in the same way as your first project, and open http://localhost:3000. In Admin > Databases > Add a database select MySQL and enter:

| Setting | Value |
|---|---|
| Display name | Customer Support |
| Host | localhost (when both run on your laptop) |
| Port | 3306 |
| Database | customer_support |
| Username/password | Your MySQL credentials |

Prefer a dedicated read-only account with access to customer_support. Do not commit passwords or connection secrets.

Save and wait for schema sync. Click New > Dashboard and name it Customer Support Performance. Open Metabase Queries.sql, copy each numbered query separately, choose New > SQL query, select Customer Support, paste, run, choose visualization, save to the dashboard.

| Query | Visualization |
|---|---|
| 1. Total tickets | Number |
| 2. Open tickets | Number |
| 3. SLA compliance (%) | Number (percent suffix; query already returns 74.6) |
| 4. Average resolution hours | Number |
| 5. Monthly ticket volume | Line |
| 6. SLA by team | Bar (percent suffix) |
| 7. Ticket status | Pie or donut |
| 8. Missed SLA by priority | Bar |

Place the four KPI cards on the first row, then the monthly and team charts below, then status and priority. The dashboard preview uses a stacked bar for ticket status; a pie or donut also communicates the same counts. Save the dashboard and capture your actual screenshots for GitHub.

For the first demo, build KPI 1, KPI 3 and charts 5 and 6 first, then add the remaining four questions.

Official references:
- https://www.metabase.com/docs/latest/databases/connections/mysql
- https://www.metabase.com/docs/latest/dashboards/introduction

## 5. GitHub

Create a repository named customer-support-analysis and upload the contents of this folder, including Data and Results. README will display the included result images automatically. The images are rendered workbook and query results, with a dashboard preview; replace the preview with your own live screenshot after connecting Metabase. No live application was configured here.
