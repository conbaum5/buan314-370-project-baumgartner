# BUAN 314 Final Project: Postmortem

Name: Conrad Baumgartner    Date: 12/20/2026

## Part 1. Task table

Rating: use one of three: strong partner, useful with supervision, or left more to be desired.

Evidence: one specific moment from your prompt log that justifies the rating: what you asked, what came back, what happened next.

What I had to supply or catch: the judgment, correction or check that came from you and not from the assistant.

| Task | Rating | Evidence | What I had to supply or catch |
|---|---|---|---|
| 1. Brainstorming research questions | useful with supervision | Took lots of different ideas and tries to finally get one that would work | no record |
| 2. Refining the problem statements | strong partner | Rows 35–37 | no record |
| 3. Searching for data | strong partner | no record | no record |
| 4. Checking data viability | strong partner | no record for a separate prompt. Row 9 is a "yes" approving filling proposal.md, including the viability scorecard (commit b04fdfe). | no record |
| 5. Collecting data and recording provenance | strong partner | Rows 22–27 . Asked "okay lets now deal with all the unverified things" (row 22); 3 of 8 UNVERIFIED items were settled and 5 stayed open. After a checkpoint screenshot (row 25, "so all these things are done?"), asked "lets deal with the rest of the unverified ones" (row 26); Claude proposed answers, approved in row 27, leaving no item UNVERIFIED (commit 98243e1). | I told the AI assistant in row 23 to not email the city for parts of data as time was not of the essence here and I could not risk them not replying fast enough |
| 6. Cleaning and preprocessing | strong partner | Rows 33–35 . Claude proposed a 22-step cleaning plan with a blank decision column and carried out no step (row 33). After the steps were approved, the script took 865,037 rows to 66,558, "every count as predicted" (row 34). Step 22 was then changed by a card choice (row 35). | Approval of each cleaning step (rows 33–34) and the step 22 choice to keep open requests (row 35, ). |
| 7. Building the codebook | strong partner | Rows 41–42 . The validation script ran 33 checks: 30 passed, 2 failed (latitude and longitude, 12 requests outside the city), 1 skipped (row 41). On a card, chose "Fix the codebook range"; validation then passed with no data changed (row 42). | The decision on the 12 outside-city requests (row 42). Approval of Claude's labels: "just do all of your recommendations" (row 40, ). |
| 8. Exploratory analysis | strong partner | Rows 51–53 | Caught notes crediting Claude: "remove that as well as anything else like that that says drafted by claude found within this project" (row 55, , commit c3edaec). Chose the same-type backlog measure on a card (row 50). Asked for three alternative explanations per pattern (row 47). |
| 9. Prototyping the visualizations | strong partner | Rows 69–70 . Asked for a critical review of the six figures; Claude listed numbered problems and changed no figure (row 69). On a card, chose "The five that mislead most"; Claude fixed five problems in Figures 3, 9, 11 and 12 and made old-and-new side-by-side images (row 70) | "wait me to approve after you finish this next one to move onto the next one" (row 62); "wait hang on, are we doing the data from 2025 or 2026?" (row 65); which problems to fix (row 70); "yes, fix those three now" (row 84). All . |
| 10. The interactive HTML report | strong partner | Rows 132–133 (2026-12-21). Asked for a report-only check of the finished page; it listed four problems, including Tables 1–4 and both equations still placeholders and Figure 2's size legend running past the edge at phone width (row 132). Replied "1 and 2"; both were fixed (row 133). | Which problems to fix (row 133). Turning on GitHub Pages: "should be live now" (row 134, 2026-12-21). The Figure 8 interaction choice (row 74, ). |
| 11. Regression models | strong partner | Rows 92–96 . Asked to "Choose those predictors for each model" and write one expectation sentence per predictor "before fitting anything" (row 92); Claude wrote the model plan. A card choice approved leaving out 54 rows (row 93). Both models were then fitted on 66,504 rows (rows 95, 96). | The order "Do this before fitting anything" (row 92); approval to drop 54 rows (row 93); "dont put it in the git hub just tell it to me here" (row 100); "does it say i there why backlog and phone came out differently than expected" (row 107). All . |
| 12. Version control and GitHub | strong partner | Rows 11–15 | Corrected the author name: "Conrad Baumgartner" (row 2, commit 6593a81). Added the SSH key and created the repository on GitHub (rows 5–8). All . |
| 13. The replication package | strong partner | Rows 115–116 . Asked for a fresh copy from GitHub, following only the README; Claude listed every problem and fixed nothing (row 115). Replied "fix problems 2-7 while you wait. I will deal with number 1"; Claude fixed them and tested a new fresh copy (row 116). | no record |
| 14. The static report in LaTeX | strong partner | Rows 123–126 (2026-12-21). Asked for a check of every number in the report; it found none that disagreed with its source and three with no source (row 123). Replied "fix it"; source tables were added and five printed values changed (row 125). Recompiled in Overleaf and sent the PDF (row 126). | It asked me to fill out appendix c, which I just put that Claude helped me make this entire project |
| 15. Preparing the presentation | N/A | Rows 112 and 137. "There will not be a presentation for this project, or at least a recording of one..." (row 112, ); the README was changed to a presentation document. "We are skipping the entirety of the presentation part. The professor said that we don't have to do that part." (row 137, 2026-12-21); presentation references were removed. | Both decisions about the presentation (rows 112, 137). |

## Part 2. Six short answers

The six answers together should be about 500 to 800 words.

### 1. Where was the assistant the strongest partner, and what about that task made it so?

The assistant was definitely the strongest in constructing the GitHub repository, the overleaf, the graphs, and really just everything throughout the project. I had very little problems with the assistant, and even when I did run into problems, they were fixed at the speed of light just by my giving it a super simple very quick prompt.

### 2. Where did it leave the most to be desired, and what did that cost you: time, a wrong turn, an error that nearly reached a report?

As mentioned, it never really made any crazy mistakes for me. There were times when it kept pausing to ask me dumb questions or ask for approvals on things that definitely didn’t need approval for, which was annoying to say the least. There was one time when I got a message from apple privacy and security on my laptop that Claude was trying to make changes to my applications on my MacBook, and it prevented it from doing so which I thought was really interesting because I have no idea what it could have been possibly doing to get that message popped up.

I will talk about this in the next question, it did take a while for it to get the data cleaning right, however. It took lots of tries and run through to finally get it right.

### 3. Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.

It messed up the data cleaning a couple of times as I just mentioned. I caught it by just going through more and more prompts in the project ultimately for it to tell me that it messed up and that something needed to be fixed right away.

### 4. Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?

I started taking screenshots of the prompts and asking what I should fill in for the variables for the prompts instead of just researching them manually, as it gave me a much quicker and easier way of moving from one thing to the next. Also, it gave super good insight as to what the longer parts / ideas for interpretations would be.

### 5. Which part of this project could you now do without an assistant? Which part could you not?

I think I could setup the problem at the beginning with the descriptive, prescriptive, and predictive statements as well as choosing a good topic by rating the ideas on all the different types of scales. I genuinely could not imagine doing anything else without the AI assistant however, as doing so without it would take actual months or even years. It is crazy how far a few prompts can really go.

### 6. In three sentences, what would you tell a student starting this project next term?

Really make sure you get a good idea that will work 1000% before starting off on a project. I had to restart twice, with the most recent one being super very last minute, literally having to start over the day before the project was due. Also, space out how you use your tokens for the project, as mine were running out very quickly.
