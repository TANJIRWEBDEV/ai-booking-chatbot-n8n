# AI Booking Chatbot (n8n + Gemini + Supabase + Framer)

A website chatbot that answers questions, books real free times and cancels appointments, without double bookings. Built as 6 connected n8n workflows for a fictional salon.

[![Demo of the booking chatbot](docs/demo-preview.gif)](docs/demo.mp4)

**[Watch the full demo video](docs/demo.mp4)** (1:43) · **[Read the case study](https://contra.com/p/YZRWMckm-ai-booking-chatbot-or-n8n-ai-agent-gemini-llm-supabase-framer)**

![n8n workflows](docs/cover.png)

## What it does

- Answers questions about services, prices and opening hours from a Google Sheet
- Offers free times based on opening hours, Google Calendar and saved bookings
- Shows a summary and waits for a clear "yes" before it books or cancels
- Saves the booking, adds it to Google Calendar and emails a confirmation
- Finds and cancels bookings by phone number
- When the owner closes a day, emails the affected customers to pick a new time

## How it works

```mermaid
flowchart LR
    A[Website chat] --> B[AI Agent: Gemini]
    B --> C[Google Sheets: services and hours]
    B --> D[Free Slots]
    B --> E[Book Slot]
    B --> F[Find Bookings]
    B --> G[Cancel Booking]
    E --> D
    E --> H[(Supabase)]
    E --> I[Google Calendar]
    E --> J[Gmail]
    F --> H
    G --> H
    G --> I
    G --> J
    I --> K[Calendar Watcher]
    K --> D
    K --> H
    K --> J
```

| Workflow | Job |
|---|---|
| `01-chat-receptionist` | AI agent with chat memory and 6 tools |
| `02-free-slots` | JavaScript that calculates the free times for a service and date |
| `03-book-slot` | Checks the time again, saves the booking, creates the event, sends the email |
| `04-find-bookings` | Looks up upcoming bookings by US phone number |
| `05-cancel-booking` | Needs a matching phone number and a clear yes |
| `06-calendar-watcher` | Reacts when the owner closes a day, adds a walk-in or deletes a booking |

## Design decisions

**The database prevents double bookings.** Two people can both see the same free time, so checking the calendar is not enough. A PostgreSQL exclusion constraint refuses overlapping bookings:

```sql
constraint no_overlap exclude using gist (
  tstzrange(start_at, end_at) with &&
) where (status = 'booked')
```

Tested with two requests for one slot sent at the same moment: one was saved, the other was refused and offered the nearest free times.

**The AI talks, code decides.** Gemini runs the conversation. JavaScript works out the free times, and the workflow checks the customer's last message for a clear yes before saving anything.

## Tech stack

n8n, Google Gemini, Supabase (PostgreSQL), Google Calendar, Google Sheets, Gmail, Framer, JavaScript, SQL

## Setup

You need n8n, a Supabase project, a Google account and a Gemini API key.

1. **Database:** run [`database/schema.sql`](database/schema.sql) in the Supabase SQL editor.
2. **Google Sheet:** make one spreadsheet with three tabs named `Services`, `Hours` and `Settings`, then import the matching file from [`sheets/`](sheets) into each. The values are examples.
3. **Google Calendar:** create a calendar for the salon.
4. **Import the workflows** from [`workflows/`](workflows), starting with `02-free-slots`.
5. **Add your credentials** to the Google, Gmail, Postgres and Gemini nodes. None are included here.
6. **Replace the placeholders:**

| Placeholder | Where | Replace with |
|---|---|---|
| `YOUR_GOOGLE_SHEET_ID` | 01, 02, 04 | Your spreadsheet |
| `YOUR_CALENDAR_ID` | 02, 03, 05, 06 | Your calendar |
| `FREE_SLOTS_WORKFLOW_ID` | 01, 03, 06 | Your imported `02-free-slots` |
| `BOOK_SLOT_WORKFLOW_ID` | 01 | Your imported `03-book-slot` |
| `FIND_BOOKINGS_WORKFLOW_ID` | 01 | Your imported `04-find-bookings` |
| `CANCEL_BOOKING_WORKFLOW_ID` | 01 | Your imported `05-cancel-booking` |
| `owner@example.com` | 06 | The owner's email |

7. **Activate** all six workflows, then connect your website chat to the chat URL from `01-chat-receptionist`.

## Current limits

- One stylist and one calendar
- Phone matching is made for US numbers
- To move a booking, the bot cancels the old one and books a new one
- The timezone is `America/New_York` in the Settings sheet and in a few nodes

## Screenshots

**1. Chat Receptionist**

![Chat Receptionist](docs/1-chat-receptionist.png)

**2. Free Slots**

![Free Slots](docs/2-free-slots.png)

**3. Book Slot**

![Book Slot](docs/3-book-slot.png)

**4. Find Bookings**

![Find Bookings](docs/4-find-bookings.png)

**5. Cancel Booking**

![Cancel Booking](docs/5-cancel-booking.png)

**6. Calendar Watcher**

![Calendar Watcher](docs/6-calendar-watcher.png)

## About

Designed and built by Tanjir I., Framer Expert and n8n automation developer.

[Case study](https://contra.com/p/YZRWMckm-ai-booking-chatbot-or-n8n-ai-agent-gemini-llm-supabase-framer) · [Website](https://tanjir-i.framer.website/) · [Contra](https://contra.com/tanjir_islam_e2rkus05) · [LinkedIn](https://www.linkedin.com/in/tanjir-i-5ab6b6373/)
