# Customer Support Analysis

A small operations analytics project that tracks customer support workload and service-level agreement (SLA) performance. The dataset contains synthetic tickets from January to March 2026. Each ticket has a team, priority, status, channel and resolution time.

## Problem

A support manager needs to know how many tickets are open, which teams miss resolution targets, and where to investigate delays. This project turns a ticket export into a simple performance report.

## Tools

Google Sheets, Python (Pandas and NumPy), MySQL and Metabase.

## Workflow

1. Inspect the source data in Sheets and calculate SLA outcomes using formulas and a priority lookup.
2. Clean the CSV in Python, validate ticket IDs and export clean records.
3. Load the records and SLA targets into MySQL. Use joins, aggregations and a CTE to compare teams.
4. Build a Metabase dashboard from saved SQL questions.

## Findings

| Metric | Result |
|---|---:|
| Raw records | 303 |
| Unique tickets | 300 |
| Resolved tickets | 260 |
| Open tickets | 40 |
| SLA compliance (resolved only) | 74.6% |
| Average resolution time (resolved only) | 21.1 hours |

Technical has the lowest compliance (63.3%) and the most missed SLA tickets (29). Delivery has the highest compliance (86.8%). Billing has the largest open backlog (12). These are areas to investigate, not evidence of causes. Monthly ticket volume was 106, 87 and 107.

Targets are 8 hours for High, 24 for Medium and 48 for Low. A resolved ticket meets SLA when its resolution time is at or below its priority target. Open tickets have no resolution time and are excluded from SLA compliance and average resolution time.

## Spreadsheet

The workbook includes raw data, a cleaned snapshot, a priority lookup and formula-based reports. It can be imported into Google Sheets.

![Spreadsheet summary](Results/Spreadsheet%20Summary.png)

## Python

The notebook removes three exact duplicates, fixes text formatting, fills five missing channels with Unknown, checks ticket IDs and calculates SLA results. It uses only Pandas and NumPy and contains saved outputs.

![Python results](Results/Python%20Results.png)

## SQL

The database script creates two tables and a reporting view. The analysis file contains eleven queries, including a JOIN and a CTE. The query results were checked in SQLite using the same data and query logic.

![SQL results](Results/SQL%20Results.png)

## Dashboard

Eight SQL questions are ready to run in Metabase. The preview is rendered from actual query results; it is not a screenshot of a running Metabase instance.

![Dashboard preview](Results/Dashboard%20Preview.png)

## Run the project

Open [Setup.md](Setup.md) for instructions. The dataset is fictional and safe to share. It contains no customer names or real company records. No API, Apps Script, additional Python analytics library or live data connection is used.

The workbook, notebook and database start with the same snapshot. If the input changes, rerun the notebook, refresh the workbook and reload the database separately. The supplied SQL inserts are for the original sample.
