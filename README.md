# Customer Support Ticket Analysis (SQL)

Analysis of 360 customer support tickets from a food and grocery delivery service (Jan–Mar 2025) to find what drives low customer satisfaction (CSAT) and where the support team can improve.

**Tools:** SQL (SQLite / MySQL compatible) · Window functions · CASE buckets · Aggregations

> This project is based on my experience as a Customer Support Associate on a food-delivery BPO process. The dataset is a sample dataset I created to reflect the ticket types I handled; it contains no real customer data.

---

## Business questions

1. Which issue types create the most tickets, and which ones hurt CSAT the most?
2. How do Chat, Call and Email compare on response time and CSAT?
3. Which agents need coaching on resolution time?
4. Does slow resolution actually lower CSAT?

## Dataset

`support_tickets.csv`: 360 rows, 10 columns

| Column | Description |
|---|---|
| ticket_id | Unique ticket number |
| created_date | Date the ticket was raised |
| channel | Chat / Call / Email |
| city | Bhopal, Indore, Jabalpur, Gwalior |
| category | Delivery Delay, Refund, Wrong Item, Payment Issue, App Issue |
| agent_id | Agent who handled the ticket |
| first_response_min | Minutes until the first reply |
| resolution_hrs | Hours until the ticket was closed |
| reopened | 1 if the customer reopened the ticket |
| csat | Customer rating, 1 to 5 |

All queries are in [`analysis.sql`](analysis.sql).

---

## Key numbers

| Total tickets | Avg first response | Avg resolution | Avg CSAT | Reopen rate |
|:---:|:---:|:---:|:---:|:---:|
| **360** | **8.3 min** | **16.4 hrs** | **3.93 / 5** | **11.7%** |

## Findings

### 1. Refunds and wrong items are the real problem, not delivery delays

| Category | Tickets | Share | Avg resolution (hrs) | Avg CSAT | Reopen rate |
|---|---:|---:|---:|---:|---:|
| Delivery Delay | 130 | 36.1% | 3.8 | 4.40 | 3.8% |
| Wrong Item | 69 | 19.2% | 23.9 | 3.68 | 24.6% |
| Refund | 65 | 18.1% | 39.2 | **3.02** | 21.5% |
| Payment Issue | 59 | 16.4% | 14.5 | 3.97 | 6.8% |
| App Issue | 37 | 10.3% | 10.0 | 4.32 | 5.4% |

Delivery delays are the biggest category by volume but are closed fast and rated well. Refund tickets take 10 times longer to close and get the lowest rating. Wrong-item and refund tickets are reopened about 1 in 4 to 1 in 5 times, which means the first fix often does not solve the customer's problem.

```mermaid
%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "#2563eb"}}}}%%
xychart-beta
    title "Avg CSAT by issue category"
    x-axis ["Delivery Delay", "App Issue", "Payment", "Wrong Item", "Refund"]
    y-axis "CSAT (1-5)" 0 --> 5
    bar [4.40, 4.32, 3.97, 3.68, 3.02]
```

### 2. Slow resolution clearly lowers CSAT

| Resolution time | Tickets | Avg CSAT |
|---|---:|---:|
| 0–4 hrs | 105 | 4.48 |
| 4–24 hrs | 168 | 4.13 |
| 24–48 hrs | 59 | 3.25 |
| 48+ hrs | 28 | **2.18** |

```mermaid
%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "#2563eb"}}}}%%
xychart-beta
    title "CSAT drops as resolution time grows"
    x-axis ["0-4 hrs", "4-24 hrs", "24-48 hrs", "48+ hrs"]
    y-axis "Avg CSAT" 0 --> 5
    line [4.48, 4.13, 3.25, 2.18]
```

Once a ticket crosses 24 hours, CSAT falls by about a full point.

### 3. Email is 15 times slower to first response

| Channel | Tickets | Avg first response (min) | Avg CSAT |
|---|---:|---:|---:|
| Chat | 196 | 2.5 | 3.92 |
| Call | 104 | 1.6 | 4.02 |
| Email | 60 | 38.5 | 3.83 |

### 4. Two agents need coaching

Using `RANK()` on average resolution time, agents **A03 (25.7 hrs)** and **A07 (19.8 hrs)** are the slowest, against a best of 12.4 hrs (A05). A03 also has the lowest CSAT (3.63).

---

## Recommendations

1. **Refund SLA:** set a 24-hour target for refund tickets and give agents direct refund approval up to a small amount, since refunds are slow and lowest rated.
2. **First-time fix for wrong items:** add a checklist (photo proof, replacement or refund choice) to cut the ~25% reopen rate.
3. **Escalation alert at 24 hours:** CSAT drops sharply after this point, so open tickets should be flagged to a team lead.
4. **Coaching:** pair A03 and A07 with top performers A05 and A01 for call and chat reviews.
5. **Email auto-acknowledgement:** reply within minutes with a ticket number and expected timeline.

## How to run

1. Load `support_tickets.csv` into a table named `support_tickets` (SQLite, MySQL or PostgreSQL).
2. Run the queries in `analysis.sql` one by one.

---

**Author:** Mitesh Kant Jha · [LinkedIn](https://www.linkedin.com/in/mitesh-kant-jha-8131261b8)
