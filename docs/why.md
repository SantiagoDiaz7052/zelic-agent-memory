# Why agent memory rots

Most agent memory projects fail the same way. Not because the storage is bad, but because nothing decides what should **not** be stored, and nothing decides what should be **removed**.

This is a short design note on the five failure modes and the rules that defend against each one. If you are building your own memory system, this is the part worth copying.

## Failure mode 1: the landfill

**Mechanism.** The agent stores every turn. Retrieval gets slower, the injected context gets longer, and the signal-to-noise ratio drops until the agent is reading a transcript instead of a memory.

**Symptom.** You ask a simple question and get a paragraph that starts with "In our previous conversations you mentioned…".

**Why it happens.** Storing is cheap; deciding is expensive. A system that stores everything never has to make a judgement call, so it never makes a wrong one — it just gets worse slowly.

**Defense: selection at write time.** In this project, nothing is written unless it changes a future action. "Had a long session" is not memory. "We chose SQLite over Postgres because the dataset fits in 40 MB" is.

## Failure mode 2: the agent believes its own summaries

**Mechanism.** The agent summarizes a conversation, stores the summary, and later reads the summary as fact. Each generation drifts from what actually happened.

**Symptom.** The agent confidently states a preference the user never expressed.

**Why it happens.** Summaries are lossy in a specific way: they keep the shape of an idea and drop the qualifiers. "He seemed interested in Rust" becomes "he uses Rust".

**Defense: mandatory evidence.** Every inference in `relaciones.md` carries a verbatim quote. If there is no quote, there is no entry. This does not prevent the agent from being wrong, but it makes the wrongness **visible and auditable** — you can read the quote and decide whether it supports the claim.

This is the single highest-value rule in the whole design. Without it, you have a machine that writes fiction about you and cites itself.

## Failure mode 3: nothing is ever forgotten

**Mechanism.** A fact was true in March, false in June. Both entries live in the store. Retrieval picks the older one because it has more confirmations.

**Symptom.** The agent gives you an answer that was correct two months ago.

**Why it happens.** Appending is easy. Deciding that something is no longer true requires knowing it *changed*, which requires attention.

**Defense: states and retirement.** Every inference starts as `semilla`. Three reinforcements and it becomes `afianzado`. A seed nobody reinforces in 45 days is deleted. And any removal is logged in `CAMBIOS.md` with a reason, so forgetting is auditable too.

Deleting is the feature. A memory that only grows is a landfill with a search bar.

## Failure mode 4: every belief has the same weight

**Mechanism.** A guess from one offhand comment and a fact confirmed five times are stored identically. Retrieval treats them the same.

**Symptom.** The agent acts on a hunch with the confidence of a verified fact.

**Why it happens.** Most schemas have no place to put confidence. A row is a row.

**Defense: confidence is a field.** `estado: semilla | obs: 1` versus `estado: afianzado | obs: 4`. Cheap to implement, and it changes how the agent hedges.

## Failure mode 5: the agent repeats its own mistakes

**Mechanism.** The agent recommends an approach that failed three weeks ago, because nothing recorded that it failed.

**Symptom.** You say "we already tried that" for the fourth time.

**Why it happens.** Almost every memory system models *the user*. Almost none models *the agent*. User memory is a product feature; agent self-knowledge is not, so nobody builds it.

**Defense: `autoconocimiento.md`.** The agent logs its own failures with the lesson. Not "I made a mistake" — the specific thing it did, and the rule that prevents it next time.

This is the cheapest rule to implement and the one that most changes behavior. It is also the reason this repo exists: the transcript in the README shows an agent quoting its own past error, which is a thing very few systems can do at all.

## What this does not solve

Being explicit about the limits:

- **No semantic search.** Retrieval is `grep`. That is fine for 50–150 entries and bad for 5.000. If you need embeddings, use a different tool.
- **No automatic capture.** The agent decides what to write, which means it can also decide not to. Discipline is the failure mode, not storage.
- **No multi-user isolation.** One folder, one person.
- **No cross-device sync.** Files on disk. Sync them with whatever you already use.
- **No guarantee of truth.** Evidence makes lies auditable, not impossible.
- **Quotes are the wrong evidence for behavior patterns.** A stated preference can be quoted verbatim. "Tends to rewrite instead of fixing" cannot — it is a pattern across events, not a sentence. The rule is strict on purpose, and it means some true observations get rejected for lack of a citable line. Relaxing it to "any observation counts" would reopen failure mode 2. The honest trade-off is that behavioral inferences need several quotes accumulated over time, or they do not get stored at all.

## Why Markdown files

Because you can read them. That sounds like a joke; it is the whole argument.

A memory system the user cannot inspect is a system the user cannot correct. When memory is a vector store, the only interface to your own data is the agent's summary of it. When memory is six files, you open them and delete the line that is wrong.

The cost of that choice is real: no embeddings, no fuzzy search, no scale. The benefit is that the agent's beliefs about you are a text file you can read in thirty seconds.
