# Dashboard fixes (Power BI)

The data, notebook and SQL are corrected and agree to the penny. The dashboard (`Product Analytics Cohort Analysis.pbix`) still needs the fixes below. I could not edit the compressed Power BI data model outside Power BI Desktop, so these are written for you to apply. **None of the DAX has been run in Power BI Desktop**, so check each result against the expected values at the end.

Apply in order. Table names follow your model: `Sales`, `DimDate`, `DimCustomer`.

## 1. One definition of a completed sale

Your measures currently mix three definitions. Revenue and orders include cancellations, units are filtered to `Transaction Status = "Completed"`, and customers include a blank ID.

**Add a calculated column** on `Sales` (Table view → New column):

```DAX
Is Sale =
NOT ( LEFT ( Sales[InvoiceNo], 1 ) = "C" )
    && Sales[Quantity] > 0
    && Sales[UnitPrice] > 0
```

**Redefine these existing measures** (edit them in place, so every visual updates):

```DAX
Total Revenue =
CALCULATE ( SUM ( Sales[Total Revenue] ), Sales[Is Sale] = TRUE () )

Total Orders =
CALCULATE ( DISTINCTCOUNT ( Sales[InvoiceNo] ), Sales[Is Sale] = TRUE () )

Total Customers =
CALCULATE ( DISTINCTCOUNTNOBLANK ( Sales[CustomerID] ), Sales[Is Sale] = TRUE () )

Total Units =
CALCULATE ( SUM ( Sales[Quantity] ), Sales[Is Sale] = TRUE () )

Average Order Value =
DIVIDE ( [Total Revenue], [Total Orders] )

Active Countries =
CALCULATE (
    DISTINCTCOUNT ( Sales[Country] ),
    Sales[Is Sale] = TRUE (),
    NOT ( Sales[Country] IN { "Unspecified", "European Community" } )
)
```

This changes what the dashboard shows: revenue from 9.73M to about 10.64M, orders from 25.90K to 19,960, customers from 4,373 to 4,338, and countries from 38 to 36.

## 2. "vs Prior Period" labels

Every `... Previous Period` measure either shifts the whole range by a month, or compares against a range that has no data. Replace each one with this pattern, which returns blank when no full earlier period exists:

```DAX
Total Revenue Previous Period =
VAR s  = MIN ( DimDate[Date] )
VAR e  = MAX ( DimDate[Date] )
VAR ps = s - ( DATEDIFF ( s, e, DAY ) + 1 )
VAR FirstSale = CALCULATE ( MIN ( Sales[Date] ), ALL ( Sales ) )
RETURN
    IF ( ps >= FirstSale,
         CALCULATE ( [Total Revenue], DATESBETWEEN ( DimDate[Date], ps, s - 1 ) ) )
```

Repeat it for **Total Orders, Total Customers, Total Units, Average Order Value, Active Countries, New Customers, Returning Customers** and **Average Revenue per Customer / per Unit**, changing only the measure in the `CALCULATE`.

Then edit every `... Growth %` measure to drop the third `DIVIDE` argument, so a blank prior period stays blank instead of showing 0.00%:

```DAX
Total Revenue Growth % =
DIVIDE ( [Total Revenue] - [Total Revenue Previous Period], [Total Revenue Previous Period] )
```

With the full date range selected, the cards will show a blank comparison. Narrow the slicer to see real comparisons.

## 3. Retention

`Retention Rate = Returning Customers / Total Customers` is the cause of the **0.75%**. "Returning" is defined as having a first purchase before the selected range, so over the full range almost nobody counts.

Replace it with a repeat-purchase rate:

```DAX
Retention Rate =
VAR Repeaters =
    COUNTROWS (
        FILTER (
            VALUES ( Sales[CustomerID] ),
            NOT ISBLANK ( Sales[CustomerID] )
                && CALCULATE ( DISTINCTCOUNT ( Sales[InvoiceNo] ), Sales[Is Sale] = TRUE () ) >= 2
        )
    )
RETURN DIVIDE ( Repeaters, [Total Customers] )
```

Rename the card "Repeat Customer Rate" if you like. It should show **65.6%**.

### Cohort matrix (the "100%" bars)

Add two calculated columns on `Sales`:

```DAX
Cohort Month =
CALCULATE (
    MIN ( Sales[Purchase Month] ),
    ALLEXCEPT ( Sales, Sales[CustomerID] ),
    Sales[Is Sale] = TRUE ()
)

Months Since Cohort =
DATEDIFF ( Sales[Cohort Month], Sales[Purchase Month], MONTH )
```

Add three measures:

```DAX
Cohort Size =
CALCULATE (
    DISTINCTCOUNTNOBLANK ( Sales[CustomerID] ),
    Sales[Is Sale] = TRUE (),
    REMOVEFILTERS ( Sales[Months Since Cohort] ),
    REMOVEFILTERS ( Sales[Purchase Month] )
)

Cohort Active Customers =
CALCULATE ( DISTINCTCOUNTNOBLANK ( Sales[CustomerID] ), Sales[Is Sale] = TRUE () )

Cohort Retention % =
DIVIDE ( [Cohort Active Customers], [Cohort Size] )
```

Build a **matrix**: rows `Sales[Cohort Month]`, columns `Sales[Months Since Cohort]`, values `Cohort Retention %`. Remove the old "Cohort Month Performance" bar chart.

## 4. Chart errors found in the screenshots

| Page | Visual | Problem | Fix |
|---|---|---|---|
| Executive overview | Revenue Trend | The x-axis lists months by revenue (November, December, October, September, May...), so a falling line is just a sorted bar chart | Use `DimDate` year-month as the axis, sorted ascending by date. Page 3 already does this correctly |
| Customer & cohort | Cumulative Customers Over Time | The axis runs 2011-12 to 2010-12, so a cumulative line appears to fall | Sort the axis ascending |
| Customer & cohort | Customer Retention Rate Over Time | Same reversed axis | Sort ascending |
| Customer & cohort | Cohort table | A **01-12-1999** cohort of 33 customers. Most likely a placeholder date for customers with no completed purchase (4,373 minus 4,340 cohort customers is 33) | Filter it out, or set the date to blank in Power Query |
| All pages | Currency | Values show `$`, but the data is GBP | Set measure format to `£#,0.00` |
| Several pages | Insight text boxes | Text is typed in by hand (for example "only 0.75%") and goes stale | Rewrite after fixes, or build dynamic text with `FORMAT` |
| Sales & market | Customers by country donut | Shows each country's share of the top 5 only (UK 94.3%), not of all customers (about 90%) | Retitle it "Top 5 countries", or remove the top-N filter |

## 5. One duplicate row

The model includes one exact duplicate row, so it will show revenue about £3.90 higher than the notebook and SQL (and 2 more units). Remove it in Power Query (**Transform data → Sales → Home → Remove rows → Remove duplicates** on the nine source columns) if you want every tool to agree exactly.

## Expected values after the fixes

Select the full date range, then check each against this table.

| Measure | Expected |
|---|---:|
| Total Revenue | £10,642,107 (£10,642,111 if the duplicate stays) |
| Total Orders | 19,960 |
| Total Customers | 4,338 |
| Total Units | 5,572,418 (5,572,420 with the duplicate) |
| Average Order Value | £533.17 |
| Active Countries | 36 |
| Repeat Customer Rate | 65.6% |
| Cohort Retention %, cohort Dec 2010, month 1 | 36.6% |
| Cohort Retention %, cohort Jan 2011, month 1 | 22.1% |
| Cohort Retention %, cohort Mar 2011, month 1 | 15.0% |

Then retake the five screenshots, replace the files in `assets/screenshots/` keeping the same names, and rerun `python scripts/build_visuals.py` to rebuild the tour GIF.
