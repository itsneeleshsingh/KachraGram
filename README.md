![KachraGram ? a community for useful materials, people and ideas](docs/assets/kachragram-banner.svg)

# KachraGram

KachraGram is a community platform that connects people who have rural waste materials with people who can use them. It is our submission to **AVISHKAAR Season 4 Hackathon 2026** for **Problem Statement #8: Value Addition to Rural Waste for Better Waste Management**.

## Explore the platform

<table>
  <tr>
    <td width="50%">
      <img src="docs/assets/community-feed.jpg" alt="KachraGram community feed" />
      <h3>Create and share posts</h3>
      Share materials, requests and ideas through <strong>Available</strong>, <strong>Wanted</strong>, <strong>Made from Waste</strong> and <strong>Learn</strong> posts. Add photos, likes and comments.
    </td>
    <td width="50%">
      <img src="docs/assets/discover-batches.jpg" alt="Discover map with nearby listings and a potential batch" />
      <h3>Discover nearby materials</h3>
      Find listings by approximate location, select a potential batch and send each owner a message with their listing and quantity. Real listings can also receive separate collection requests.
    </td>
  </tr>
  <tr>
    <td width="50%">
      <img src="docs/assets/messages.jpg" alt="KachraGram direct messages" />
      <h3>Talk to the community</h3>
      Message community members directly to ask about availability or discuss a listing. Wanted posts can start a conversation with their author.
    </td>
    <td width="50%">
      <img src="docs/assets/value-lab.jpg" alt="Value Lab pathways for coir, mushrooms and banana rope" />
      <h3>Explore uses with Value Lab and AI</h3>
      Browse researched pathways for coconut husk, rice straw and banana pseudostem. Ask AI about materials, draft posts and summarize selected listings.
    </td>
  </tr>
</table>

Sample listings and conversations are illustrative: fictional owners cannot receive messages or requests. Selecting a potential batch does not reserve materials or confirm a transaction. Verify AI suggestions and check safety, feasibility and local requirements before acting.

## The problem and solution

Useful agricultural and rural materials are often scattered across communities, making small quantities difficult to find and collect. KachraGram brings listings, people and practical reuse ideas together so materials can find a next use.

## How it works

```mermaid
flowchart LR
    A["Material owner<br/>shares a listing"] --> B["Buyer discovers<br/>available materials"]
    B --> C["Select one or more<br/>potential listings"]
    C --> D["Send an individual<br/>request to each owner"]
    D --> E{"Owner<br/>decides"}
    E -->|Accepts| F["Accepted<br/>track in My Activity"]
    E -->|Declines| G["Declined<br/>buyer sees the response"]
    F --> H["Participant may<br/>mark collected"]
    B -.-> I["Value Lab<br/>explore researched uses"]
    classDef green fill:#e5f0e0,stroke:#759a7a,color:#173b25,stroke-width:1px;
    classDef dark fill:#245239,stroke:#245239,color:#ffffff,stroke-width:1px;
    classDef warm fill:#f4eee3,stroke:#b59b78,color:#493c2f,stroke-width:1px;
    class A,B,C,D,I green;
    class E,F,H dark;
    class G warm;
```

A potential batch is only a selection. Requests are separate, and acceptance does not automatically schedule a pickup or payment.

## System architecture

```mermaid
flowchart LR
    User["User"] --> App["React + Vite frontend"]
    App --> Supabase["Supabase Auth and APIs"]
    Supabase --> DB[("Postgres + RLS")]
    Supabase --> Storage["Supabase Storage"]
    App --> Map["Leaflet + OpenStreetMap tiles"]
    App --> AI["Server-side AI endpoint"]
    AI --> Supabase
    AI --> Groq["Groq API"]
    classDef app fill:#e5f0e0,stroke:#759a7a,color:#173b25;
    classDef service fill:#245239,stroke:#245239,color:#ffffff;
    class User,App app;
    class Supabase,DB,Storage,Map,AI,Groq service;
```

In local development, the AI endpoint runs in the Vite server. For a hosted app, it runs as a Supabase Edge Function and needs its own server-side secret configuration.

## Tech stack

- **Frontend:** React, Vite, CSS and Lucide icons
- **Backend:** Supabase Auth, Postgres, Row Level Security, Storage and Edge Functions
- **Map:** Leaflet, React Leaflet and OpenStreetMap tiles
- **AI:** Groq API through a server-side endpoint

## Getting started

### Prerequisites

- Node.js 20 or later and npm
- A Supabase project
- A Groq API key for the optional AI features

### Install and configure

```bash
npm install
```

Copy `.env.example` to `.env.local` and set the public Supabase project URL and publishable or anon key:

```env
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_ANON_KEY=your_supabase_publishable_or_anon_key
```

In the Supabase SQL editor, run these files **once, in order** for a new project: `supabase/schema.sql`, `supabase/part2.sql`, `supabase/demo_examples.sql`, `supabase/demo_interactions.sql`, `supabase/part3.sql`, `supabase/part4.sql`, `supabase/part6.sql`, `supabase/seed_showcase.sql`, `supabase/messages.sql`, `supabase/demo_messages.sql` and `supabase/listing_availability.sql`. Existing projects that already have these migrations should not rerun them. The current KachraGram Supabase project already has the demo interactions and showcase seed applied.

For local AI, create `supabase/functions/.env`:

```env
GROQ_API_KEY=your_groq_api_key
GROQ_MODEL=openai/gpt-oss-20b
```

**Keep the Groq key server-side.** Never put it in a `VITE_` variable, frontend code or Git. The model is configurable. For a hosted app, configure the Groq key as a Supabase Edge Function secret and deploy `material-assistant` with JWT verification enabled.

Set the Supabase Auth Site URL and redirect allow list for your local and deployed URLs. If email confirmation is enabled, users must confirm their email before signing in; production email delivery also requires appropriate SMTP configuration.

```bash
npm run dev
```

Open the local URL printed by Vite. To run the automated tests and production build:

```bash
node --test tests/*.test.js
npm run build
```

Discover maps a limited set of general town locations; posts with a custom town or village remain visible in the feed without a map marker. OpenStreetMap tiles require an internet connection.

## Live demo

[Open KachraGram](https://kachra-gram.vercel.app/)

## Team and hackathon details

- **Hackathon:** AVISHKAAR Season 4 Hackathon 2026
- **Problem statement:** #8 — Value Addition to Rural Waste for Better Waste Management
- **Team name:** BitCoders
- **Team member:** Neelesh Singh
