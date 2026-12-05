-- 2_update_text_LLMEvalDW.sql   (run AFTER script 1)
-- Loads the corrected PromptText and ModelResponse: Hindi responses aligned to their own prompts
-- (the raw export had them shifted one row) and garbled characters repaired.
-- Updates rows IN PLACE in DimPrompt, FactEvaluation and master_llm_eval_data_scored; keys are never touched.
-- One transaction; any error or a count other than 100 rolls everything back. Safe to re-run.

USE LLMEvalDW;
GO

SET XACT_ABORT ON;
CREATE TABLE #t (prompt_id NVARCHAR(20) NOT NULL PRIMARY KEY, ptxt NVARCHAR(MAX) NULL, resp NVARCHAR(MAX) NULL);
INSERT INTO #t (prompt_id, ptxt, resp) VALUES
  (N'P001', N'What is the chemical symbol for tungsten, and what is its atomic number?', N'The chemical symbol for tungsten is **W**, and its atomic number is **74**. 

*(Note: The symbol "W" comes from **wolfram**, the element''s older and alternative name, which is derived from the mineral wolframite.)*'),
  (N'P002', N'Which river flows through the city of Budapest?', N'The river that flows through the city of Budapest is the **Danube** (Hungarian: *Duna*). It divides the city into its two main historical parts, Buda and Pest.'),
  (N'P003', N'Who wrote the novel "One Hundred Years of Solitude", and in which country was the author born?', N'The novel *"One Hundred Years of Solitude"* was written by **Gabriel García Márquez**, and he was born in **Colombia**.'),
  (N'P004', N'In what year did the Berlin Wall fall?', N'The Berlin Wall fell in **1989** (specifically on November 9, 1989).'),
  (N'P005', N'What is the approximate speed of light in a vacuum, in metres per second?', N'The approximate speed of light in a vacuum is **$300,000,000$ metres per second** (or $3 \times 10^8$ m/s). 

For a more precise value, it is approximately **$299,792,458$ metres per second**.'),
  (N'P006', N'Which organelle is known as the powerhouse of the cell, and which molecule does it primarily produce?', N'The organelle known as the powerhouse of the cell is the **mitochondria** (singular: mitochondrion). 

It primarily produces **adenosine triphosphate (ATP)**, which is the main energy currency of the cell, through a process called cellular respiration.'),
  (N'P007', N'Which planet in our solar system has the shortest orbital period around the Sun?', N'**Mercury** has the shortest orbital period around the Sun. It takes only about **88 Earth days** to complete one full orbit.'),
  (N'P008', N'What is the capital city of Australia?', N'The capital city of Australia is **Canberra**.'),
  (N'P009', N'Who proposed the general theory of relativity, and in what year was it published?', N'The general theory of relativity was proposed by **Albert Einstein** and was published in **1915**.'),
  (N'P010', N'What does the HTTP status code 404 mean?', N'The HTTP status code **404 Not Found** means that the server was able to communicate with the website''s host, but **it could not find the specific page or resource** requested by the user. 

In simple terms: The server is saying, "I understand what you are looking for, but I can''t find it."

### Common Reasons for a 404 Error:
* **Broken links:** The link you clicked points to a URL that doesn''t exist.
* **Deleted or moved pages:** The website owner deleted the page or changed its URL (slug) without setting up a redirect.
* **Typoed URL:** You (or the person who shared the link) typed the web address incorrectly in the address bar.

### Fun Fact:
The number **404** is often said to originate from Room 404 at CERN (where the World Wide Web was invented), where the central database was supposedly housed. However, this is actually an internet urban legend; the numbers in HTTP status codes were simply chosen systematically by the engineers who created the protocol.'),
  (N'P011', N'What is the key difference between mitosis and meiosis?', N'The key difference between mitosis and meiosis comes down to **their overall purpose and the type of cells they produce**:

*   **Mitosis** is used for **growth and repair**. It produces **two identical diploid cells** (cells with a complete set of chromosomes, exact copies of the parent cell).
*   **Meiosis** is used for **sexual reproduction**. It produces **four genetically unique haploid cells** (gametes like sperm and egg cells, which have half the number of chromosomes).

Here is a quick breakdown of how that difference plays out:

| Feature | Mitosis | Meiosis |
| :--- | :--- | :--- |
| **Purpose** | Growth, tissue repair, asexual reproduction | Production of sex cells (sperm and egg) |
| **Where it happens** | Somatic (body) cells | Germ cells (in ovaries and testes) |
| **Number of divisions** | **1** division | **2** divisions |
| **Number of daughter cells** | **2** cells | **4** cells |
| **Genetic identity** | Cells are **genetically identical** | Cells are **genetically unique** (due to crossing over) |
| **Chromosome number** | **Diploid** ($2n$) - stays the same | **Haploid** ($n$) - cut in half |'),
  (N'P012', N'Which treaty formally ended World War I between the Allied Powers and Germany?', N'The treaty that formally ended World War I between the Allied Powers and Germany was the **Treaty of Versailles**. It was signed on June 28, 1919, exactly five years after the assassination of Archduke Franz Ferdinand, and went into effect on January 10, 1920.'),
  (N'P013', N'What is the largest hot desert in the world by area?', N'The largest hot desert in the world is the **Sahara Desert**. 

It covers an area of approximately **9.2 million square kilometers** (3.6 million square miles) across North Africa, making it roughly the size of the United States or China. 

*(Note: While Antarctica and the Arctic are technically classified as "polar deserts" and are larger in area, the Sahara is by far the largest **hot** desert).*'),
  (N'P014', N'What is the worst-case time complexity of binary search on a sorted array of n elements?', N'The worst-case time complexity of binary search on a sorted array of $n$ elements is **$O(\log n)$** (logarithmic time). 

This occurs because the algorithm divides the search space in half with each step, meaning the maximum number of comparisons needed to find an element (or determine it isn''t there) is proportional to the base-2 logarithm of $n$.'),
  (N'P015', N'What does the Gini coefficient measure, and what do the values 0 and 1 represent?', N'The **Gini coefficient** (or Gini index) is a statistical measure used to gauge the **inequality** within a distribution. Most commonly, it is used to measure **income or wealth inequality** within a nation or a specific population, but it can be applied to any quantifiable distribution (such as land ownership or energy consumption).

Here is what the extreme values represent:

*   **0 (Zero): Perfect Equality**
    *   A Gini coefficient of 0 means that every individual or household has the exact same amount of income or wealth. There is no disparity whatsoever (e.g., if 10% of the population holds 10% of the wealth).
*   **1 (One): Perfect Inequality**
    *   A Gini coefficient of 1 (or 100%) means that a single individual or household holds 100% of the total income or wealth, while everyone else has zero. 

### How to Interpret It:
Usually expressed as a decimal between 0 and 1 (or multiplied by 100 to range from 0 to 100 as a percentage), **higher numbers indicate higher inequality**. 

*   **0.20 – 0.35:** Typically seen in more egalitarian societies with robust social safety nets (e.g., many Nordic countries).
*   **0.40 – 0.50:** Often seen in countries with high levels of income disparity (e.g., the United States or several Latin American and Sub-Saharan African nations).

*(Note: While theoretically the Gini coefficient can only range from 0 to 1, in rare cases of negative income or wealth—such as severe debt—it can technically exceed 1, though this is uncommon.)*'),
  (N'P016', N'List the benefits of regular exercise in exactly 3 bullet points, with no more than 12 words per bullet.', N'* Regular physical activity strengthens your heart and lowers cardiovascular disease risk.
* Consistent workouts boost mental health by reducing anxiety and depressive symptoms.
* Routine exercise helps maintain a healthy weight and builds muscle strength.'),
  (N'P017', N'Respond only in valid JSON with exactly two keys, "city" and "country", and no other text: Where is the Colosseum located?', N'{
  "city": "Rome",
  "country": "Italy"
}'),
  (N'P018', N'Explain photosynthesis in exactly two sentences.', N'Photosynthesis is the process by which plants, algae, and some bacteria convert sunlight, water, and carbon dioxide into oxygen and energy in the form of sugar. This vital biological mechanism sustains plant growth and provides the breathable oxygen and primary food source necessary for almost all life on Earth.'),
  (N'P019', N'Write a four-line poem about autumn in which every line begins with the letter S.', N'Scarlet maples drop their amber leaves,
Silver frost upon the meadow gleams,
Shortened days and cool, crisp breezes blow,
Sleeping earth prepares for winter''s dreams.'),
  (N'P020', N'Summarize the plot of Romeo and Juliet in under 50 words without using the names "Romeo" or "Juliet".', N'Two teens from bitterly feuding families secretly marry, defying their parents. A tragic series of misunderstandings leads them to take their own lives. Their heartbreaking deaths finally unite the grieving households in peace.'),
  (N'P021', N'Give me a numbered list of 5 tips for a first-time public speaker. The third tip must be written entirely in capital letters.', N'Here are 5 tips for a first-time public speaker:

1. Know your material thoroughly so you can rely on your understanding rather than memorizing every single word.
2. Practice your speech out loud multiple times, ideally in front of a mirror or a trusted friend, to get comfortable with the pacing.
3. REMEMBER TO BREATHE DEEPLY AND SLOWLY BEFORE AND DURING YOUR PRESENTATION TO KEEP YOUR NERVES UNDER CONTROL.
4. Arrive early at the venue to familiarize yourself with the stage, the microphone, and the overall setup.
5. Focus on connecting with your audience rather than trying to deliver a flawless performance; remember they are rooting for your success.'),
  (N'P022', N'Translate "Good morning, how are you?" into French, Spanish, and German. Present the result as a markdown table with the columns "Language" and "Translation".', N'Here is the translation in the requested languages:

| Language | Translation |
| :--- | :--- |
| French | Bonjour, comment ça va ? *(or "Bonjour, comment allez-vous ?" for formal)* |
| Spanish | Buenos días, ¿cómo estás? *(or "¿cómo está?" for formal)* |
| German | Guten Morgen, wie geht es dir? *(or "wie geht es Ihnen?" for formal)* |'),
  (N'P023', N'Write a product description for a reusable stainless-steel water bottle in exactly 60 words.', N'Stay hydrated on the go with our premium stainless-steel water bottle. Engineered with advanced double-wall vacuum insulation, it keeps your favorite drinks ice-cold for 24 hours or piping hot for 12 hours. The sleek, sweat-proof design fits easily into bags and cup holders. Eco-friendly, durable, and BPA-free, it is the ultimate sustainable companion for your daily adventures. Sip smarter today!'),
  (N'P024', N'Respond with only the single word "yes" or "no", in lowercase and with no punctuation: Is 91 a prime number?', N'no'),
  (N'P025', N'Write an email that politely declines a meeting invitation. Put the subject line inside <subject></subject> tags and keep the body to exactly three sentences.', N'<subject>Declining meeting invitation: [Meeting Name]</subject>

Thank you for inviting me to discuss [Meeting Topic], as I always appreciate the opportunity to collaborate with the team. Unfortunately, I have a scheduling conflict at that time and will not be able to attend. Please keep me updated on any key takeaways or decisions made during the discussion.'),
  (N'P026', N'Explain what an API is to a ten-year-old in no more than 4 sentences, and do not use the words "interface" or "software".', N'Imagine you are at a restaurant and want to order your favorite food. The waiter takes your order to the kitchen, where the chefs prepare it, and then brings the yummy meal back to your table. An API is just like that helpful waiter, carrying messages back and forth between two different computer programs. Because of this digital messenger, your favorite apps can talk to each other and share fun information instantly!'),
  (N'P027', N'Output a CSV with the header row name,age,city followed by exactly three rows of fictional people. Output nothing except the CSV.', N'name,age,city
Alice Smith,28,New York
Bob Jones,34,London
Charlie Brown,42,Tokyo'),
  (N'P028', N'Write a limerick about a forgetful programmer, and end your response with the exact phrase "The end."', N'There once was a coder named Pete,
Whose memory was incomplete.
He’d write a whole script,
Then suddenly flipped,
And asked, "Where''s the function I meat?"

The end.'),
  (N'P029', N'List the first five prime numbers in descending order, separated by semicolons, with no other text.', N'11; 7; 5; 3; 2'),
  (N'P030', N'Rewrite this sentence first in the passive voice, then in a more formal register, labelling the two versions "Passive:" and "Formal:": "The team finished the report before the deadline."', N'Passive: The report was finished by the team before the deadline.

Formal: The report was completed prior to the stipulated deadline.'),
  (N'P031', N'A notebook and a pen cost ₹110 in total. The notebook costs ₹100 more than the pen. How much does the pen cost? Show your reasoning.', N'The pen costs **₹5**. 

Here is the step-by-step reasoning:

1. **Set up the variables:**
   Let the cost of the pen be $x$.
   Since the notebook costs ₹100 more than the pen, the cost of the notebook is $x + 100$.

2. **Set up the equation:**
   The total cost of the notebook and the pen is ₹110.
   $$\text{Cost of pen} + \text{Cost of notebook} = 110$$
   $$x + (x + 100) = 110$$

3. **Solve for $x$:**
   Combine the like terms:
   $$2x + 100 = 110$$
   
   Subtract 100 from both sides:
   $$2x = 110 - 100$$
   $$2x = 10$$
   
   Divide by 2:
   $$x = 5$$

So, the pen costs **₹5** (and the notebook costs ₹105, which adds up to ₹110 in total and is ₹100 more than the pen).'),
  (N'P032', N'All bloops are razzies, and all razzies are lazzies. Are all bloops definitely lazzies? Explain your answer.', N'**Yes, all bloops are definitely lazzies.**

Here is the step-by-step explanation using logic:

1. **Premise 1:** All bloops are razzies. (This means if something is a bloop, it is guaranteed to be inside the group of razzies.)
2. **Premise 2:** All razzies are lazzies. (This means if something is a razzie, it is guaranteed to be inside the larger group of lazzies.)

Since every bloop is a razzie, and every razzie is also a lazzie, the bloops are essentially nested inside the razzies, which are nested inside the lazzies. Therefore, by the transitive property, any bloop must also be a lazzie.'),
  (N'P033', N'A train leaves a station at 9:15 AM travelling at 80 km/h. A second train leaves the same station 30 minutes later on the same track in the same direction at 100 km/h. At what time does the second train catch up to the first? Show your working.', N'To find out when the second train catches up to the first, we can calculate the distance the first train travels during the 30-minute head start, and then determine how long it takes for the second train to close that gap.

**Step 1: Calculate the first train''s head start distance.**
* The first train leaves at 9:15 AM and the second leaves at 9:45 AM (30 minutes later).
* 30 minutes is equal to $0.5$ hours.
* Speed of the first train = $80\text{ km/h}$.
* Distance = Speed $\times$ Time
  $$\text{Distance} = 80\text{ km/h} \times 0.5\text{ hours} = 40\text{ km}$$

So, when the second train starts at 9:45 AM, the first train is already **40 km** ahead.

**Step 2: Calculate the relative speed.**
* Speed of the second train = $100\text{ km/h}$.
* Speed of the first train = $80\text{ km/h}$.
* Relative speed (how fast the second train closes the gap) = $100\text{ km/h} - 80\text{ km/h} = 20\text{ km/h}$.

**Step 3: Calculate the time it takes to catch up.**
* Time = $\frac{\text{Distance}}{\text{Relative Speed}}$
* $\text{Time} = \frac{40\text{ km}}{20\text{ km/h}} = 2\text{ hours}$

It takes the second train **2 hours** from the time *it* starts to catch up to the first train.

**Step 4: Determine the exact time.**
* The second train started at 9:45 AM.
* $9:45\text{ AM} + 2\text{ hours} = 11:45\text{ AM}$.

**Answer:**
The second train catches up to the first train at **11:45 AM**.'),
  (N'P034', N'Three boxes are labeled "Apples", "Oranges", and "Apples & Oranges", but every label is wrong. You may pull out one fruit from one box without looking inside. Which box should you pick from to correctly relabel all three, and why?', N'You should pick from the box labeled **"Apples & Oranges"**. 

Here is why:

1. **All labels are wrong.** This means the box labeled "Apples & Oranges" *cannot* actually contain both apples and oranges. It must contain either *only apples* or *only oranges*.
2. **Pull one fruit.** Suppose you pull an **apple** out of the box labeled "Apples & Oranges". 
3. **Deduce the rest:**
   * Since that box yielded an apple, it must be the **"Apples"** box (remember, its original label was definitely wrong).
   * Now look at the remaining two boxes: one is labeled "Apples" and the other is labeled "Oranges". 
   * Since you know the "Apples" label is wrong, and the actual "Apples" box is the one you just tested, the box labeled "Apples" cannot contain apples. Therefore, it must contain **"Apples & Oranges"** (the only other option).
   * By elimination, the last box (labeled "Oranges") must contain **"Oranges"**. 

*(If you pulled an orange instead, you would follow the exact same logic in reverse!)*'),
  (N'P035', N'What is the next number in the sequence 2, 6, 12, 20, 30, ...? State the rule that generates it.', N'The next number in the sequence is **42**.

**The Rule:**
There are two common ways to describe the rule for this sequence:

1. **Adding consecutive even numbers:** 
   * Start with 2.
   * Add 4 to get 6.
   * Add 6 to get 12.
   * Add 8 to get 20.
   * Add 10 to get 30.
   * Therefore, add the next even number (**12**) to 30 to get **42**.

2. **Algebraic formula ($n \times (n + 1)$):**
   * $1 \times 2 = 2$
   * $2 \times 3 = 6$
   * $3 \times 4 = 12$
   * $4 \times 5 = 20$
   * $5 \times 6 = 30$
   * Therefore, the 6th number is $6 \times 7 = \mathbf{42}$.'),
  (N'P036', N'Alice is taller than Bob. Carol is shorter than Bob. Dave is taller than Alice. List all four people from tallest to shortest.', N'To find the order from tallest to shortest, let''s break down the clues:

1. "Alice is taller than Bob" means: Alice > Bob
2. "Carol is shorter than Bob" means: Bob > Carol (so Alice > Bob > Carol)
3. "Dave is taller than Alice" means: Dave > Alice

Putting it all together from tallest to shortest:
1. **Dave**
2. **Alice**
3. **Bob**
4. **Carol**'),
  (N'P037', N'Is this argument logically valid? "If it rains, the ground gets wet. The ground is wet. Therefore, it rained." Explain why or why not.', N'**No, this argument is not logically valid.** 

### Explanation:

In formal logic, this specific error in reasoning is known as **"Affirming the Consequent."** 

To understand why it is invalid, let''s break down the logical structure of the argument:

1. **Premise 1 (Conditional):** If $P$ (it rains), then $Q$ (the ground gets wet).
2. **Premise 2 (Observation):** $Q$ (the ground is wet).
3. **Conclusion:** Therefore, $P$ (it rained).

Even if both premises are true, the conclusion does **not** *have* to be true. Why? Because rain is not the *only* thing that can make the ground wet. Other things could have caused it—for example, a broken sprinkler, someone washing their car, or morning dew. 

Because the ground being wet can happen for reasons other than rain, you cannot guarantee that it rained just because the ground is wet. 

### A Classic Analogy:
* *If you are in Paris, you are in France. You are in France. Therefore, you are in Paris.* 
*(Invalid, because you could be in Lyon or Marseille).*'),
  (N'P038', N'A farmer has 17 sheep, and all but 9 of them run away. How many sheep does the farmer have left? Explain how you got your answer.', N'The farmer has **9** sheep left.

**Explanation:**
The riddle states that "all but 9 of them run away." This means that 9 sheep did *not* run away and stayed behind with the farmer. Therefore, the farmer is left with those 9 sheep.'),
  (N'P039', N'Two fair six-sided dice are rolled. What is the probability that at least one of them shows a six? Give the answer as a fraction and show your steps.', N'To find the probability that at least one of the two fair six-sided dice shows a six, it is easiest to use the **complementary probability** method (the probability of the opposite event).

**Step 1: Determine the total number of possible outcomes.**
When rolling two six-sided dice, each die has 6 outcomes. 
Total outcomes = $6 \times 6 = 36$.

**Step 2: Find the probability of the opposite event.**
The opposite of "at least one die shows a six" is that **neither** die shows a six (meaning both dice land on numbers 1 through 5).

* Number of outcomes where the first die is not a 6: 5 options (1, 2, 3, 4, 5)
* Number of outcomes where the second die is not a 6: 5 options (1, 2, 3, 4, 5)

Number of outcomes with no sixes = $5 \times 5 = 25$.

**Step 3: Calculate the probability of getting no sixes.**
$$\text{P(no sixes)} = \frac{\text{Number of outcomes with no sixes}}{\text{Total number of outcomes}} = \frac{25}{36}$$

**Step 4: Calculate the probability of the desired event (at least one six).**
The sum of the probability of an event and its complement is always 1.
$$\text{P(at least one six)} = 1 - \text{P(no sixes)}$$
$$\text{P(at least one six)} = 1 - \frac{25}{36} = \frac{36}{36} - \frac{25}{36} = \frac{11}{36}$$

**Answer:**
The probability that at least one of the dice shows a six is **$\frac{11}{36}$**.'),
  (N'P040', N'You have 8 identical-looking coins, and exactly one is slightly heavier than the rest. Using a balance scale, what is the minimum number of weighings needed to guarantee finding the heavy coin? Describe the strategy.', N'The minimum number of weighings needed to guarantee finding the heavy coin is **2**.

Here is the strategy to achieve this:

### **Weighing 1:**
1. Divide the 8 coins into three groups: **Group A (3 coins)**, **Group B (3 coins)**, and **Group C (2 coins)**.
2. Place **Group A** on the left pan and **Group B** on the right pan. Leave **Group C** off the scale.

* **Outcome 1:** If the scale tips (say, Group A is heavier), you know the heavy coin is inside **Group A**.
* **Outcome 2:** If the scale balances, it means the heavy coin is in **Group C** (the two coins you didn''t weigh).

*(By the end of Weighing 1, you have successfully narrowed down the suspect coins from 8 down to either 3 or 2).*

---

### **Weighing 2:**
Depending on the outcome of Weighing 1, proceed as follows:

* **If the heavy coin is in Group A (3 coins):**
  1. Take any 2 coins from Group A and weigh them against each other (one on each pan).
  2. If one is heavier, that’s your heavy coin.
  3. If they balance, the 3rd unweighed coin from Group A is the heavy coin.

* **If the heavy coin is in Group C (2 coins):**
  1. Weigh the 2 coins from Group C against each other (one on each pan).
  2. The heavier side is the heavy coin.

By using this divide-and-conquer method with groups of 3, you can eliminate the vast majority of the coins in the very first step.'),
  (N'P041', N'Explain how the phrase "table a motion" means different things in American and British English, and give one example sentence for each.', N'The phrase **"table a motion"** is a classic example of a "false friend" in international English. Because the word "table" can be used as both a noun and a verb, it developed completely opposite meanings in American and British parliamentary procedure. 

Here is how the phrase differs between the two regions:

### 1. American English: To Postpone
In the United States, to "table" a motion means to **set it aside, postpone it, or drop it indefinitely**. When a committee or board tables a motion, they are usually killing the proposal or delaying its discussion to an unspecified future date (often with the intention of never bringing it back up).

* **American Example:** "Due to a lack of time and budget concerns, the city council voted to **table the motion** regarding the new park until the next fiscal year."

### 2. British English: To Bring Forward for Discussion
In the United Kingdom (and many other Commonwealth countries, such as Canada, Australia, and India), to "table" a motion means to **bring it forward for consideration or introduce it** right now. The imagery here is literally placing a document on the table for everyone in the room to read and discuss. 

* **British Example:** "The opposition party decided to **table a motion** of no confidence against the Prime Minister ahead of the upcoming summit."

---

### Summary
* **US:** To *table* = to **delay/kill** an idea.
* **UK:** To *table* = to **present/start** an idea. 

*(Note: Because of this ambiguity, international organizations often avoid using the phrase altogether to prevent confusion, opting instead for clearer terms like "postpone," "defer," or "submit.")*'),
  (N'P042', N'A colleague in India writes: "Please do the needful and revert at the earliest." Explain what this likely means to someone unfamiliar with Indian English, then rewrite it in neutral international business English.', N'### What it means

To someone unfamiliar with Indian Business English (IBE), the phrase **"Please do the needful and revert at the earliest"** can sound slightly archaic, overly formal, or even demanding. Here is the breakdown:

*   **"Do the needful":** This means "take whatever necessary actions are required to complete the task we have been discussing." Instead of specifying *what* needs to be done, it relies on context (e.g., signing a document, fixing a bug, approving a budget). 
*   **"Revert":** In standard British and American English, "revert" means to return to a previous state or condition (e.g., "revert to the old software version"). However, in Indian English, it is routinely used to mean **"reply," "get back to me,"** or **"respond."**
*   **"At the earliest":** This means "as soon as possible" (ASAP). 

**In short, the colleague is saying:** *"Please take care of the required tasks and get back to me as soon as you can."*

---

### Rewritten in Neutral International Business English

Depending on the urgency and the relationship with your colleague, here are a few ways to express this more naturally in standard global business communication:

**Option 1: Direct and standard (Good for general use)**
> "Please take care of this and let me know when it’s done."

**Option 2: Professional and polite (Good for clients or senior colleagues)**
> "Please proceed with this and update me as soon as possible."

**Option 3: Action-oriented (Best if there are specific steps to take)**
> "Please complete these steps and get back to me by [Date/Time]."'),
  (N'P043', N'Explain why the word "football" refers to different sports in the United States, the United Kingdom, and Australia, and say which sport it typically means in each.', N'The word **"football"** refers to different sports in the United States, the United Kingdom, and Australia due to the historical evolution of word-shortening in 19th-century Britain, combined with how these various sports were exported and adapted globally. 

Here is why the term means different things in each country, and what it typically refers to today:

---

### 1. United Kingdom
* **What it means:** Association Football (Soccer).
* **Why:** In 19th-century England, schools and universities played various forms of "football," a term used for any game played on foot with a ball (as opposed to on horseback). To bring order, the English Football Association (FA) was formed in 1863 to standardize the rules of **"Association Football."** Oxford and Cambridge university students loved adding "-er" to abbreviations of words (e.g., *rugger* for rugby, *fresher* for freshman). They shortened "Association" to **"assoc,"** and then added "-er," creating the slang term **"soccer."** 

When the British exported these games around the world, they brought both Rugby Football and Association Football. In the UK, Association Football was the dominant game, so it simply kept the name "football," while the other variant became known as "rugby."

### 2. United States
* **What it means:** American Football.
* **Why:** In the late 19th century, American universities began playing a hybrid of rugby and association football. The American version evolved heavily through rule changes introduced by innovators like Walter Camp, emphasizing the forward pass, the line of scrimmage, and downs. 

Crucially, while the British popularized the word "soccer" for Association Football, Americans adopted that term to distinguish it from their own rapidly growing hybrid sport, which they simply called "football" because the ball is shaped to be 11 inches long and is primarily advanced by carrying or throwing it (though the foot is used for punts and field goals). 

### 3. Australia
* **What it means:** Australian Rules Football (often called "Aussie Rules" or "Footy").
* **Why:** Australia developed its own unique code of football in Melbourne in the late 1850s to keep cricketers fit during the winter. Because Australia was geographically isolated and developed its sports culture independently before global rule-sets were standardized, Australian Rules Football became the dominant winter football code in states like Victoria, South Australia, and Western Australia. 

When Australians say "football" (or "footy"), they almost always mean Aussie Rules—though in northern states like New South Wales and Queensland, "football" is increasingly used to refer to Rugby League. "Soccer" is exclusively used for Association Football in Australia.

---

### Summary Table

| Country | What "Football" Means | The Sport with the "Foot" in the Name |
| :--- | :--- | :--- |
| **United Kingdom** | Association Football (Soccer) | Played primarily with the feet. |
| **United States** | American Football | Played primarily with the hands (feet used for kicking only occasionally). |
| **Australia** | Australian Rules Football | Played with hands and feet in a 360-degree oval-field game. |'),
  (N'P044', N'Write a short, sincere condolence message for a Muslim colleague whose father has just passed away. It should be culturally respectful without being overly religious in tone.', N'Here is a short, sincere, and culturally respectful message:

"Dear [Name], 

I was so deeply sorry to hear about the passing of your father. Sending my heartfelt condolences to you and your family during this difficult time. Keeping you all in my thoughts and wishing you peace and comfort. 

With deepest sympathy,

[Your Name]"'),
  (N'P045', N'My salary offer is "12 lakh per annum". How would that be written in the Western (million-based) numbering system, and roughly how much is it per month in rupees?', N'Here is the breakdown of your salary offer in both regards:

### 1. In the Western Numbering System
* **12 Lakh** is written as **1.2 Million**.
* Numerically, it is written as **1,200,000**.

*(In the Western system, a million is 10 lakhs, so 1.2 million equals 12 lakhs).*

### 2. Per Month in Rupees (Gross)
Assuming your 12 lakh per annum is your **Gross CTC** (Cost to Company) before taxes and deductions:
* **₹1,200,000 ÷ 12 months = ₹1,00,000 per month** (1 Lakh per month).

*Note: Depending on your company''s structure (which might include performance bonuses, gratuity, or insurance), your actual in-hand (take-home) salary each month will likely be a bit lower than ₹1,00,000 after tax deductions (TDS) and Provident Fund (PF).*'),
  (N'P046', N'Compare how British, American, and Indian English differ for these words: "colour", "lift", "pavement", and "prepone". Note any that are not standard in some varieties.', N'“Colour”, “lift” (elevator) and “pavement” (footpath) are standard in both British and Indian English but not in American English, which uses “color”, “elevator” and “sidewalk” (and where “pavement” instead means the road surface), while “prepone” is standard only in Indian English, since British speakers say “bring forward” and Americans say “move up”.'),
  (N'P047', N'Is it rude to refuse a second serving of food when invited to someone''s home for dinner? Explain how the answer varies across cultures and give practical advice for a guest who is unsure.', N'In short: **It depends entirely on the culture.** 

What is considered polite manners in one country (declining food to be polite) can be seen as an insult or a sign of deep discomfort in another (where refusing food implies you dislike the meal or feel unwelcome). 

Here is a breakdown of how the answer varies across cultures, followed by practical advice for navigating this situation when you are unsure.

---

### Part 1: How the Answer Varies Across Cultures

#### 1. The "Polite Refusal" Cultures (East Asia, Parts of South Asia, and the Middle East)
* **The Norm:** In many Asian and Middle Eastern cultures, initial hospitality involves persistent offering. Hosts view it as their duty to ensure guests are over-fed, and guests are expected to show modesty by initially refusing seconds (or even thirds). 
* **The Dynamic:** A host might say, *"Please, have more,"* and the guest is expected to say, *"Oh no, thank you, I am completely full, you have fed me too well!"* The host will then insist, *"No, please, try this,"* and the guest may eventually relent. 
* **The Meaning:** Refusing the *first* offer of seconds is often just part of a polite social dance. However, persistent refusal after multiple insistences eventually becomes a firm "no."

#### 2. The "Direct and Honest" Cultures (North America, Northern Europe, Australia)
* **The Norm:** Direct verbal communication is preferred. "No, thank you" is taken at face value.
* **The Dynamic:** If a host asks, *"Would you like some more?"* and you say, *"No, thank you, I’m full,"* the host will generally smile, say okay, and clear your plate. 
* **The Meaning:** In these cultures, insisting that a guest eat more after they have declined can be seen as pushy or overbearing. Conversely, declining is not seen as an insult; it’s assumed you are simply managing your own appetite.

#### 3. The "Insistent Hospitality" Cultures (Southern Europe, Latin America, Slavic Cultures, and Parts of the Middle East)
* **The Norm:** Food is love, abundance, and identity. A host feels that a guest refusing food means the host has failed in their duties.
* **The Dynamic:** Simply saying "no" once will rarely stop a host in Italy, Greece, Mexico, or Poland. They will pile food onto your plate anyway, or repeat the offer with emotional weight (*"Please, just a little bit, for me?"*).
* **The Meaning:** Refusing food flatly can genuinely hurt the host’s feelings, as it disrupts the warmth and generosity they are trying to project.

---

### Part 2: Practical Advice for the Unsure Guest

If you are dining in an unfamiliar cultural context and aren''t sure how to handle a second serving, use these practical strategies:

#### 1. The "Pacing" Strategy (Prevention)
The easiest way to avoid the awkwardness of refusing seconds is to manage your first plate:
* **Take small portions initially.** Leave empty space on your plate.
* **Eat slowly.** If you still have food on your plate when the host asks about seconds, it is much easier to say, *"I’m still working on this delicious first helping!"* than to refuse a completely empty plate.

#### 2. Praise the Food First
Before turning down food, always validate the host''s effort. Complimenting the meal softens the refusal. 
* *Example:* "This is honestly one of the best meals I’ve ever had, but I am completely stuffed!"

#### 3. Blame Your Biology, Not the Food
To ensure the host doesn''t think you dislike the meal, attribute your refusal to physical limitations.
* *Examples:* 
  * "My eyes were bigger than my stomach!"
  * "If I eat one more bite, I won''t be able to stand up."
  * "I have a tiny stomach/strict dietary pacing."

#### 4. The "Just a Spoonful" Compromise
In cultures where refusing is taboo (like Southern Europe or Latin America), accept a compromise rather than a hard "no."
* Ask for **"just a tiny taste"** or **"a micro-portion."** This allows the host to feel successful in feeding you without forcing you to overeat. 

#### 5. Accept a Non-Food Alternative
If you cannot possibly eat more food, accept a beverage instead. 
* *"I couldn''t possibly eat another bite, but I would love a cup of tea/coffee/water."* This keeps the hospitality loop open and shows you still want to enjoy the host''s company.'),
  (N'P048', N'A message says: "The meeting is on 04/05/26." Which dates could this mean in the US versus the UK or India, and how would you politely ask for clarification?', N'Because date formats differ around the world, **04/05/26** is completely ambiguous and could mean three different calendar dates depending on where the sender is from.

### What dates it could mean:

*   **In the United States:** The US standard format is **MM/DD/YY** (Month/Day/Year). 
    *   This means **April 5, 2026**.
*   **In the UK, India, and most of the world:** The standard format is **DD/MM/YY** (Day/Month/Year).
    *   This means **May 4, 2026**.
*   *(Technically, it could also be interpreted as YY/MM/DD [Year/Month/Day], which would mean **April 5, 2004**—though given the "26" at the end, this is extremely unlikely and almost certainly refers to the year 2026).*

***

### How to politely ask for clarification

Since confusing April 5th and May 4th could cause you to miss the meeting entirely, it is best to ask for confirmation immediately. Here are a few polite ways to phrase it:

**Option 1 (Casual & direct - good for Slack, Teams, or quick emails):**
> "Hi [Name], just to make sure I have the right date in my calendar—is the meeting on April 5th or May 4th?"

**Option 2 (Professional & clear - good for formal emails):**
> "Hi [Name], thanks for the update. Could you please confirm the exact date for the meeting? (Since date formats differ, I just want to clarify if it''s April 5th or May 4th.)"

**Option 3 (Proactive):**
> "Hi [Name], I''m looking forward to the meeting. To avoid any confusion with date formats, is that April 5th or May 4th?"'),
  (N'P049', N'A friend texts me: "Wow, thanks for showing up on time for once." Is this likely sincere or sarcastic, what cues support your reading, and how should I reply?', N'Based on the text alone, this is almost certainly **sarcastic**. 

Here is a breakdown of the cues, why it leans sarcastic, and how you can handle it.

---

### The Cues & Reading

1. **"For once":** This is the biggest cue. It implies that your default behavior is being late. If you were actually early or on time regularly, adding "for once" would be unnecessary and mean. 
2. **"Wow, thanks":** While these words can be sincere, when paired with a backhanded modifier like "for once," they usually signal feigned enthusiasm. 
3. **The Medium (Text):** Text lacks vocal tone and facial expressions, which people often use to soften teasing. Without emojis or exclamation points, dry text naturally leans toward passive-aggression or light ribbing.

**Is there *any* chance it''s sincere?** 
Only if you share a very specific type of banter where you both constantly roast each other, and you are universally known for being chronically, hilariously late (e.g., showing up 45 minutes late every single time). Even then, it''s "sarcastic humor" rather than genuine praise.

---

### How You Should Reply

How you reply depends entirely on your relationship with this friend and your current mood. Here are a few ways to play it, ranging from playful to sincere:

#### Option 1: Lean into the sarcasm (Self-deprecating & playful)
*Best if you want to acknowledge your usual lateness with a laugh and keep things light.*
* "Miracles do happen."
* "I know, right? Reset your watch."
* "Please hold your applause."
* "I was aiming for fashionably late, but I missed."

#### Option 2: The "Reverse Uno" (Teasing back)
*Best if your friendship is built on witty banter and roasting.*
* "Don''t get used to it."
* "Who hacked my phone?"
* "I had to shock the system."

#### Option 3: Own it sincerely (If you know you deserved it)
*Best if you actually struggle with punctuality and want to show you''re making an effort, or if you feel bad about past tardiness.*
* "Haha, fair. Thanks for having the patience of a saint."
* "I’m turning over a new leaf! (Or at least trying to)."

#### Option 4: The GIF / Meme response
*Sometimes a visual does the heavy lifting.*
* Send a GIF of someone bowing, a clock spinning wildly, or Leonardo DiCaprio raising a glass. 

**Recommendation:** Go with **Option 1**. Acknowledge the joke, own your past lateness, and keep the vibe fun.'),
  (N'P050', N'A customer writes: "This is the third time your app lost my data, you useless idiots. Fix it NOW." Draft a customer-support reply that de-escalates the situation without being defensive or over-apologizing.', N'Subject: Urgent: Investigating your data loss issue

Hi [Customer Name],

I completely understand your frustration. Losing data three times is unacceptable, and I am stepping in personally to make sure we get this resolved for you right now. 

I want to investigate what’s causing this and ensure your data is recovered. To help me do that immediately, could you please provide:

1. The email address associated with your account.
2. The specific device and operating system you are using.
3. A brief description of what you were doing right before the data disappeared.

Once I have these details, I will escalate this directly to our engineering team for an urgent review. I''m standing by for your reply so we can fix this.

Best regards,

[Your Name]  
[Your Title/Company Support Team]'),
  (N'HI_001', N'भारतीय संविधान की प्रारूप समिति (ड्राफ्टिंग कमेटी) के अध्यक्ष कौन थे, और संविधान किस तारीख को लागू हुआ था?', N'भारतीय संविधान की प्रारूप समिति (ड्राफ्टिंग कमेटी) के अध्यक्ष डॉ. बी. आर. अम्बेडकर थे, और भारतीय संविधान पूर्ण रूप से 26 जनवरी 1950 को लागू हुआ था।'),
  (N'HI_002', N'गंगा नदी का उद्गम कहाँ से होता है और वह अंत में किस खाड़ी में गिरती है?', N'गंगा नदी का उद्गम और अंत निम्नलिखित प्रकार से होता है:

1. **उद्गम (शुरुआत):** 
गंगा नदी का उद्गम भारत के उत्तराखंड राज्य में उत्तरकाशी जिले के **गोमुख (गंगोत्री ग्लेशियर)** से होता है। यहाँ इसे ''भागीरथी नदी'' के नाम से जाना जाता है। जब यह देवप्रयाग में अलकनंदा नदी से मिलती है, तब संयुक्त रूप से इसे **''गंगा''** कहा जाता है।

2. **अंत (मुहाना):** 
अपनी लंबी यात्रा तय करते हुए यह नदी भारत और बांग्लादेश से बहती है और अंत में **बंगाल की खाड़ी (Bay of Bengal)** में जाकर गिरती है। समुद्र में मिलने से पहले यह दुनिया का सबसे बड़ा डेल्टा (सुंदरबन डेल्टा) बनाती है।'),
  (N'HI_003', N'‘गोदान’ उपन्यास के लेखक कौन हैं, और यह किस भाषा में लिखा गया था?', N'‘गोदान’ उपन्यास के लेखक **मुंशी प्रेमचंद** हैं और यह **हिंदी** भाषा में लिखा गया था। 

यह मुंशी प्रेमचंद का अंतिम पूर्ण उपन्यास है, जो पहली बार 1936 में प्रकाशित हुआ था। इसे भारतीय साहित्य के सबसे श्रेष्ठ उपन्यासों में गिना जाता है।'),
  (N'HI_004', N'प्रकाश संश्लेषण की प्रक्रिया में पौधे कौन-सी गैस ग्रहण करते हैं और कौन-सी गैस बाहर निकालते हैं?', N'प्रकाश संश्लेषण (Photosynthesis) की प्रक्रिया में पौधे:

1. **ग्रहण करते हैं (लेते हैं):** **कार्बन डाइऑक्साइड ($\text{CO}_2$)** - पौधे वायुमंडल से कार्बन डाइऑक्साइड गैस ग्रहण करते हैं।
2. **बाहर निकालते हैं (छोड़ते हैं):** **ऑक्सीजन ($\text{O}_2$)** - इस प्रक्रिया के दौरान पौधे उप-उत्पाद (byproduct) के रूप में ऑक्सीजन गैस बाहर छोड़ते हैं, जो सभी जीव-जंतुओं के लिए सांस लेने के लिए आवश्यक है। 

इसके साथ ही, इस प्रक्रिया में पौधे सूर्य के प्रकाश और पानी का भी उपयोग करते हैं।'),
  (N'HI_005', N'क्षेत्रफल के हिसाब से भारत का सबसे बड़ा राज्य कौन-सा है?', N'क्षेत्रफल के हिसाब से भारत का सबसे बड़ा राज्य **राजस्थान** है। 

इसका कुल क्षेत्रफल लगभग 3,42,239 वर्ग किलोमीटर है।'),
  (N'HI_006', N'प्लासी का युद्ध किस वर्ष लड़ा गया था, और इसमें अंग्रेज़ों की सेना का नेतृत्व किसने किया था?', N'प्लासी का युद्ध **23 जून 1757** को लड़ा गया था। 

इस युद्ध में अंग्रेज़ों की सेना का नेतृत्व **रॉबर्ट क्लाइव (Robert Clive)** ने किया था। 

यह युद्ध ब्रिटिश ईस्ट इंडिया कंपनी और बंगाल के नवाब सिराज-उद्-दौला के बीच लड़ा गया था, जिसमें अंग्रेज़ों की जीत हुई थी और भारत में ब्रिटिश साम्राज्य की नींव पड़ी थी।'),
  (N'HI_007', N'डीएनए का पूरा नाम क्या है, और यह जीवों में क्या भूमिका निभाता है?', N'**डीएनए (DNA)** का पूरा नाम **"डीऑक्सीराइबोक्लिक एसिड" (Deoxyribonucleic Acid)** है। हिंदी में इसे **डीऑक्सीराइबो핵 अम्ल** भी कहा जाता है। 

यह सभी जीवित जीवों (मनुष्यों, जानवरों, पौधों और यहां तक कि कई वायरस) की कोशिकाओं के भीतर पाया जाने वाला एक अत्यंत महत्वपूर्ण अणु (molecule) है।

### जीवों में डीएनए की भूमिका:

डीएनए को जीव का **"मास्टर ब्लूप्रिंट"** या **"जेनेटिक कोड"** कहा जाता है। जीवों में इसकी मुख्य भूमिकाएँ निम्नलिखित हैं:

1. **आनुवंशिक जानकारी का भंडारण (Storage of Genetic Information):** 
   डीएनए माता-पिता के लक्षणों (जैसे आँखों का रंग, बालों का प्रकार, लंबाई, और यहाँ तक कि कुछ बीमारियों की संभावना) को उनके बच्चों में स्थानांतरित करता है। इसे आनुवंशिकता (Heredity) कहते हैं।

2. **प्रोटीन का निर्माण (Protein Synthesis):** 
   हमारे शरीर की संरचना और कार्यप्रणाली प्रोटीन पर निर्भर करती है। डीएनए में यह निर्देश (instructions) होते हैं कि शरीर को किस प्रकार के प्रोटीन बनाने हैं। डीएनए "आरएनए" (RNA) की मदद से इन प्रोटीनों का निर्माण करता है।

3. **कोशिका नियंत्रण और नियमन (Cellular Control):** 
   डीएनए कोशिका के भीतर होने वाली सभी गतिविधियों को नियंत्रित करता है। कौन सी कोशिका को क्या काम करना है, यह डीएनए के निर्देशों द्वारा तय होता है।

4. **विकास और रखरखाव (Development and Maintenance):** 
   एक सिंगल सेल (निषेचित अंडा) से लेकर एक पूरे वयस्क जीव के विकास की प्रक्रिया डीएनए के नियंत्रण में ही होती है। यह शरीर की टूट-फूट की मरम्मत और नई कोशिकाओं के निर्माण में भी मदद करता है।

5. **उत्परिवर्तन और विकास (Mutation and Evolution):** 
   डीएनए में समय के साथ होने वाले छोटे-छोटे बदलाव (Mutations) ही पृथ्वी पर जीवों के विकास (Evolution) का कारण बनते हैं, जिससे नई प्रजातियाँ बनती हैं।

संक्षेप में कहें तो, **डीएनए वह निर्देश पुस्तिका (manual) है जो यह बताती है कि एक जीव कैसे बनेगा, कैसे जिएगा और कैसे कार्य करेगा।**'),
  (N'HI_008', N'भारत के चंद्रयान-3 ने चाँद पर सफल लैंडिंग किस वर्ष की थी, और वह चाँद के किस क्षेत्र के पास उतरा था?', N'भारत के चंद्रयान-3 ने चाँद पर सफल लैंडिंग वर्ष **2023** में की थी। 

यह लैंडिंग **23 अगस्त 2023** को हुई थी और इसका लैंडर (विक्रम) चाँद के **दक्षिण ध्रुव (South Pole)** के पास उतरा था। इस सफलता के साथ भारत, चाँद के दक्षिणी ध्रुव के पास उतरने वाला दुनिया का पहला देश बन गया है।'),
  (N'HI_009', N'क्रमबद्ध सूची (sorted array) पर बाइनरी सर्च की सबसे खराब स्थिति की समय-जटिलता क्या होती है?', N'क्रमबद्ध सूची (sorted array) पर बाइनरी सर्च (Binary Search) की सबसे खराब स्थिति (worst-case scenario) की समय-जटिलता (time complexity) **$O(\log n)$** होती है। 

यहाँ $n$ सूची में तत्वों की कुल संख्या है। इसका मतलब यह है कि सूची का आकार जितना बड़ा होगा, खोज चरणों की संख्या उसके लघुगणک (logarithmic) रूप में बढ़ेगी।'),
  (N'HI_010', N'भारत का राष्ट्रीय पशु और राष्ट्रीय पक्षी कौन-से हैं?', N'भारत के राष्ट्रीय पशु और राष्ट्रीय पक्षी निम्नलिखित हैं:

* **राष्ट्रीय पशु:** **बाघ** (Tiger - *पैन्थ्रा टाइग्रिस*)
* **राष्ट्रीय पक्षी:** **मोर** (Peacock - *पाव क्रिस्टatus*)'),
  (N'HI_011', N'रेपो रेट क्या होता है, और इसके बढ़ने का आम तौर पर बैंक लोन की ब्याज दरों पर क्या असर पड़ता है?', N'**रेपो रेट (Repo Rate)** को आसान भाषा में समझें तो यह वह ब्याज दर (Interest Rate) है जिस पर देश का केंद्रीय बैंक (भारत में **RBI** यानी भारतीय रिजर्व बैंक) देश के कमर्शियल बैंकों (जैसे SBI, HDFC, ICICI आदि) को कर्ज देता है। 

''रेपो'' का मतलब **''Repurchase Rate''** (पुनर्खरीद दर) होता है। जब बैंकों को पैसों की शॉर्टेज (कमी) होती है, तो वे आरबीआई से कर्ज लेते हैं और इसके बदले में आरबीआई के पास अपनी सरकारी प्रतिभूतियां (Government Securities) गिरवी रखते हैं।

---

### रेपो रेट बढ़ने का बैंक लोन की ब्याज दरों पर असर:

जब आरबीआई रेपो रेट बढ़ाता है, तो उसका सीधा और तुरंत असर आम जनता के लोन पर पड़ता है। आइए इसे चरण-बद्ध तरीके से समझें:

1. **बैंकों के लिए कर्ज महंगा होना:** जब रेपो रेट बढ़ता है, तो बैंकों को आरबीआई से महंगा कर्ज मिलने लगता है। यानी बैंकों की अपनी लागत (Cost of Funds) बढ़ जाती है।
2. **लोन की ब्याज दरें बढ़ना:** अपनी बढ़ी हुई लागत को मैनेज करने के लिए बैंक इस बढ़े हुए बोझ को ग्राहकों पर डाल देते हैं। बैंक अपने लोन (जैसे होम लोन, कार लोन, पर्सनल लोन आदि) पर ब्याज दरें बढ़ा देते हैं।
3. **EMI का महंगा होना:** ब्याज दरें बढ़ने पर आपके मौजूदा लोन की **EMI (Equated Monthly Installment)** बढ़ जाती है, या फिर आपके लोन की अवधि (Tenure) लंबी हो जाती है। 
   * *उदाहरण:* मान लीजिए आपका होम लोन चल रहा है और रेपो रेट बढ़ गया है, तो बैंक आपके लोन पर ब्याज बढ़ा देगा। इससे या तो आपकी मंथली EMI बढ़ जाएगी या लोन चुकाने के साल बढ़ जाएंगे।

### निष्कर्ष:
संक्षेप में कहें तो— **रेपो रेट बढ़ना मतलब बैंकों के लिए लोन महंगा होना, और बैंकों के लिए लोन महंगा होना मतलब आम आदमी के लिए होम, कार और पर्सनल लोन का महंगा होना।** 

आरबीआई आमतौर पर देश में **महंगाई (Inflation) को नियंत्रित करने के लिए** रेपो रेट बढ़ाता है। जब बाजार में लोगों के पास पैसे ज्यादा होते हैं और महंगाई बढ़ती है, तो आरबीआई रेपो रेट बढ़ाकर लोगों की खर्च करने की क्षमता को कम करने की कोशिश करता है।'),
  (N'HI_012', N'मानव हृदय में कितने कक्ष होते हैं, और उनके नाम क्या हैं?', N'मानव हृदय में **4 (चार)** कक्ष (Chambers) होते हैं। 

इनके नाम निम्नलिखित हैं:

1. **दायाँ आलिंद (Right Atrium)** - ऊपरी दाहिना कक्ष
2. **बायाँ आलिंद (Left Atrium)** - ऊपरी बायाँ कक्ष
3. **दायाँ निलय (Right Ventricle)** - निचला दाहिना कक्ष
4. **बायाँ निलय (Left Ventricle)** - निचला बायाँ कक्ष

इनमें से ऊपरी दो कक्षों (आलिंद) को ''एट्रिया'' (Atria) और निचले दो कक्षों (निलय) को ''वेंट्रिकल्स'' (Ventricles) कहा जाता है।'),
  (N'HI_013', N'जीएसटी का पूरा नाम क्या है, और यह भारत में किस वर्ष लागू हुआ?', N'जीएसटी (GST) का पूरा नाम **''वस्तु एवं सेवा कर'' (Goods and Services Tax)** है। 

यह भारत में **1 जुलाई 2017** को लागू हुआ था।'),
  (N'HI_014', N'भारतीय संविधान के किस अनुच्छेद के अनुसार देवनागरी लिपि में हिंदी संघ की राजभाषा है?', N'भारतीय संविधान के **अनुच्छेद 343(1)** के अनुसार, देवनागरी लिपि में हिंदी संघ की राजभाषा है। 

इस अनुच्छेद में कहा गया है: 
> "संघ की राजभाषा हिंदी और लिपि देवनागरी होगी; संघ के राजकीय प्रयोजनों के लिए प्रयोग होने वाले अंकों का रूप भारतीय अंकों का अंतर्राष्ट्रीय रूप होगा।"'),
  (N'HI_015', N'सामान्य तापमान पर हवा में ध्वनि की चाल लगभग कितनी होती है? उत्तर मीटर प्रति सेकंड में दीजिए।', N'सामान्य तापमान पर हवा में ध्वनि की चाल लगभग **343 मीटर प्रति सेकंड** होती है (यह मान 20°C तापमान पर है)।'),
  (N'HI_016', N'नियमित व्यायाम के फ़ायदे ठीक 3 बुलेट पॉइंट में बताइए, और हर बुलेट पॉइंट में 10 शब्दों से ज़्यादा न हों।', N'यहाँ नियमित व्यायाम के 3 मुख्य फ़ायदे हैं:

* **यह वजन नियंत्रित करने में मदद करता है।**
* **यह मानसिक तनाव और चिंता को कम करता है।**
* **यह शारीरिक ऊर्जा और सहनशक्ति को बढ़ाता है।**'),
  (N'HI_017', N'सिर्फ़ वैध JSON में उत्तर दीजिए, जिसमें ठीक दो कुंजियाँ हों — "city" और "state" — और उसके अलावा कोई अतिरिक्त पाठ न हो: ताजमहल कहाँ स्थित है?', N'{
  "city": "आगरा",
  "state": "उत्तर प्रदेश"
}'),
  (N'HI_018', N'प्रकाश संश्लेषण को ठीक दो वाक्यों में समझाइए, और हर वाक्य का अंत पूर्ण विराम (।) से कीजिए।', N'प्रकाश संश्लेषण वह प्रक्रिया है जिसके द्वारा हरे पौधे सूर्य के प्रकाश, जल और कार्बन डाइऑक्साइड का उपयोग करके अपना भोजन (ग्वाकोज) बनाते हैं। इस पूरी प्रक्रिया में ऑक्सीजन गैस उपोत्पाद के रूप में बाहर निकलती है जो वायुमंडल को शुद्ध करती है।'),
  (N'HI_019', N'वर्षा ऋतु पर चार पंक्तियों की एक कविता लिखिए, जिसकी हर पंक्ति ‘म’ अक्षर से शुरू होती हो।', N'वर्षा ऋतु पर ‘म’ अक्षर से शुरू होने वाली चार पंक्तियों की कविता:

**म**झधार नदियाँ भर गईं, छाई घटा घनघोर,  
**म**यूरों ने पंख पसारे, नाच रहा हर मोर।  
**म**नमोहक यह मौसम आया, भीगी वसुंधरा सारी,  
**म**धुर बयार संग बरखा, लगती सबको प्यारी।'),
  (N'HI_020', N'महाभारत की कथा 60 शब्दों से कम में सारांशित कीजिए, और उसमें ‘अर्जुन’ तथा ‘कृष्ण’ नामों का प्रयोग मत कीजिए।', N'कौरवों और पांडवों के बीच हस्तिनापुर की सत्ता के लिए भीषण संघर्ष हुआ। धर्म स्थापना हेतु कुरुक्षेत्र में महान युद्ध लड़ा गया, जिसमें अधर्मी कौरव सेना का सर्वनाश हुआ। अंततः पांडवों की विजय हुई और धर्म की पुनः स्थापना हुई।'),
  (N'HI_021', N'पहली बार मंच पर बोलने वाले व्यक्ति के लिए 5 सुझावों की क्रमांकित सूची दीजिए। हर सुझाव एक ही वाक्य का हो और पूरे उत्तर में अंग्रेज़ी का एक भी शब्द न आए।', N'1. मंच पर जाने से पहले अपने भाषण का अभ्यास शीशे के सामने कई बार कर लें।

2. बोलते समय अपनी घबराहट को छुपाने के लिए गहरी सांस लें और दर्शकों से सीधे आँखें मिलाकर बात करें।

3. शुरुआत में दर्शकों का अभिवादन करें और अपनी आवाज़ को स्पष्ट तथा तेज़ रखें ताकि हर कोई सुन सके।

4. भाषण को बहुत लंबा न खींचें और मुख्य बिंदुओं पर ही अपना ध्यान केंद्रित रखें।

5. यदि बीच में कोई शब्द भूल भी जाएं, तो घबराएं नहीं बल्कि एक पल रुककर अपनी बात को आगे बढ़ाएं।'),
  (N'HI_022', N'‘आप कैसे हैं?’ का अनुवाद अंग्रेज़ी, गुजराती और बांग्ला में कीजिए। परिणाम मार्कडाउन तालिका में दीजिए, जिसके कॉलम ‘भाषा’ और ‘अनुवाद’ हों।', N'यहाँ ‘आप कैसे हैं?’ का अंग्रेज़ी, गुजराती और बांग्ला में अनुवाद मार्कडाउन तालिका में दिया गया है:

| भाषा | अनुवाद |
| :--- | :--- |
| अंग्रेज़ी (English) | How are you? |
| गुजराती (Gujarati) | તમે કેમ છો? (Tame kem chho?) |
| बांग्ला (Bengali) | আপনি কেমন আছেন? (Apni kemon achen?) |'),
  (N'HI_023', N'दोबारा इस्तेमाल होने वाली स्टील की पानी की बोतल के लिए ठीक 40 शब्दों का एक उत्पाद-विवरण लिखिए।', N'यह स्टाइलिश, दोबारा इस्तेमाल होने वाली स्टील की बोतल पर्यावरण-अनुकूल और टिकाऊ है। इसमें 24 घंटे ठंडा और 12 घंटे गर्म रहता है पानी। लीक-प्रूफ ढक्कन और मजबूत डिज़ाइन के साथ, यह जिम, ऑफिस और सफर के लिए एकदम सही है।'),
  (N'HI_024', N'सिर्फ़ एक शब्द में, ‘हाँ’ या ‘नहीं’, बिना किसी विराम-चिह्न के उत्तर दीजिए: क्या 91 एक अभाज्य संख्या है?', N'नहीं'),
  (N'HI_025', N'अपने प्रबंधक को छुट्टी माँगने के लिए एक औपचारिक ईमेल लिखिए। विषय-पंक्ति को <विषय></विषय> टैग के भीतर रखिए और ईमेल का मुख्य भाग ठीक चार वाक्यों का हो।', N'<विषय>व्यक्तिगत कारणों से दो दिन के अवकाश के लिए आवेदन - [आपका नाम]</विषय>

सविनय निवेदन है कि मुझे आवश्यक व्यक्तिगत कार्यों के कारण दिनांक [तारीख] से [तारीख] तक दो दिनों के अवकाश की आवश्यकता है। मेरी अनुपस्थिति के दौरान मेरे सभी लंबित कार्य समय पर पूरे हो जाएं, इसके लिए मैंने अपने सहकर्मी [सहकर्मी का नाम] को सभी आवश्यक जिम्मेदारियाँ सौंप दी हैं। आप से अनुरोध है कि कृपया मुझे इन दो दिनों का अवकाश प्रदान करने की कृपा करें। मैं ईमेल और फोन के माध्यम से अत्यंत आवश्यक मामलों में संपर्क के लिए उपलब्ध रहूंगा।'),
  (N'HI_026', N'एपीआई (API) क्या होता है, यह दस साल के बच्चे को ज़्यादा से ज़्यादा 4 वाक्यों में समझाइए, और ‘इंटरफ़ेस’ तथा ‘सॉफ़्टवेयर’ शब्दों का प्रयोग मत कीजिए।', N'एपीआई (API) एक अदृश्य जादूगर की तरह है जो दो अलग-अलग प्रोग्रामों को आपस में बात करने में मदद करता है। जैसे जब आप मोबाइल पर खाना ऑर्डर करने वाला ऐप खोलते हैं, तो वह एपीआई के ज़रिए ही रेस्टोरेंट के कंप्यूटर से जुड़कर आपको ताज़ा जानकारी दिखाता है। यह एक डिलीवरी ब्वॉय की तरह है जो एक जगह से जानकारी लेकर दूसरी जगह पहुँचाता है। इसके बिना अलग-अलग ऐप्स और वेबसाइट्स कभी भी आपस में मिलकर काम नहीं कर पाते।'),
  (N'HI_027', N'सिर्फ़ CSV दीजिए: पहली पंक्ति में शीर्षक नाम,उम्र,शहर हों और उसके बाद काल्पनिक लोगों की ठीक तीन पंक्तियाँ हों। इसके अलावा कुछ भी मत लिखिए।', N'नाम,उम्र,शहर
राजेश,28,दिल्ली
प्रियंका,34,मुंबई
अमित,42,बेंगलुरु'),
  (N'HI_028', N'एक भुलक्कड़ प्रोग्रामर पर चार पंक्तियों की हास्य कविता लिखिए, और अपने उत्तर का अंत ठीक इसी वाक्यांश से कीजिए: ‘समाप्त।’', N'कोड लिखकर वो रोज सुबह, पासवर्ड भूल जाता है,
''Hello World'' छापने को, पूरा सिस्टम हिलाता है!
बग ढूँढने चला था खुद, खुद को ही खो बैठा,
भूल गया घर का ताला, दफ्तर में ही सो बैठा। 
समाप्त।'),
  (N'HI_029', N'पहली पाँच अभाज्य संख्याएँ घटते क्रम में लिखिए। उन्हें देवनागरी अंकों में लिखिए, अर्धविराम (;) से अलग कीजिए, और उसके अलावा कुछ भी मत लिखिए।', N'११; ७; ५; ३; २'),
  (N'HI_030', N'नीचे दिए गए वाक्य को पहले कर्मवाच्य में और फिर अधिक औपचारिक भाषा में बदलिए। दोनों रूपों के आगे क्रमशः ‘कर्मवाच्य:’ और ‘औपचारिक:’ लिखिए। वाक्य: ‘टीम ने समय-सीमा से पहले रिपोर्ट पूरी कर ली।’', N'यहाँ दिए गए वाक्य के दोनों रूप प्रस्तुत हैं:

**कर्मवाच्य:** टीम द्वारा समय-सीमा से पहले रिपोर्ट पूरी कर ली गई।

**औपचारिक:** निर्धारित समय-सीमा से पूर्व ही टीम द्वारा रिपोर्ट का कार्य पूर्ण कर लिया गया है।'),
  (N'HI_031', N'एक कलम और एक कॉपी की कुल कीमत ₹55 है। कॉपी कलम से ₹50 ज़्यादा महँगी है। कलम की कीमत कितनी है? अपना तर्क भी दिखाइए।', N'कलम की कीमत **₹2.50** (ढाई रुपये) है।

**तर्क (Calculation):**

मान लीजिए:
* कलम की कीमत = $x$ रुपये
* कॉपी की कीमत = $y$ रुपये

प्रश्न के अनुसार, हमारे पास दो समीकरण (equations) हैं:
1. $x + y = 55$ (कलम और कॉपी की कुल कीमत ₹55 है)
2. $y = x + 50$ (कॉपी, कलम से ₹50 ज़्यादा महँगी है)

अब, समीकरण (2) के मान को समीकरण (1) में रखते हैं:
$x + (x + 50) = 55$

इसे हल करते हैं:
$2x + 50 = 55$

$2x = 55 - 50$

$2x = 5$

$x = \frac{5}{2}$

**$x = 2.5$**

चूँकि $x$ कलम की कीमत है, इसलिए **कलम की कीमत ₹2.50 है।**

*(सत्यापन: यदि कलम ₹2.50 की है, तो कॉपी इससे ₹50 अधिक यानी ₹52.50 की होगी। दोनों को जोड़ने पर कुल कीमत ₹2.50 + ₹52.50 = ₹55 होगी, जो कि प्रश्न से मेल खाती है।)*'),
  (N'HI_032', N'सभी कवि संवेदनशील होते हैं, और कुछ संवेदनशील लोग चित्रकार होते हैं। क्या इससे यह निष्कर्ष निकलता है कि कुछ कवि चित्रकार हैं? कारण सहित समझाइए।', N'**नहीं, इस कथन से यह निष्कर्ष नहीं निकलता कि "कुछ कवि चित्रकार हैं।"** 

इसे न्यायवाक्य (Syllogism) के नियमों और वेन आरेख (Venn Diagram) के माध्यम से निम्नलिखित कारणों से समझा जा सकता है:

**कथनों का विश्लेषण:**
1. **पहला कथन:** "सभी कवि संवेदनशील होते हैं।" (All Poets are Sensitive) - इसका मतलब है कि कवियों का पूरा समूह ''संवेदनशील'' लोगों के बड़े समूह के अंदर आता है।
2. **दूसरा कथन:** "कुछ संवेदनशील लोग चित्रकार होते हैं।" (Some Sensitive people are Painters) - इसका मतलब है कि ''संवेदनशील'' लोगों का एक हिस्सा ''चित्रकार'' है।

**समस्या कहाँ है? (तार्किक त्रुटि):**
दूसरा कथन यह बताता है कि संवेदनशीलता और चित्रकारिता में आपस में कुछ संबंध है, लेकिन यह संबंध **कवियों** के साथ है या नहीं, यह निश्चित नहीं है। 

इसे दो संभावनाओं (Possibilities) से समझा जा सकता है:
* **संभावना 1:** यह हो सकता है कि जो संवेदनशील लोग चित्रकार हैं, वे वे लोग हों जो *कवि नहीं हैं* (जैसे कोई आम व्यक्ति जो संवेदनशील भी है और चित्रकार भी)। इस स्थिति में, कवि और चित्रकार का समूह अलग-अलग रहेगा।
* **संभावना 2:** यह भी हो सकता है कि कुछ कवि चित्रकार हों (यह संभव है, लेकिन निश्चित नहीं है)। 

न्यायवाक्य का एक मुख्य नियम यह है कि **जो निष्कर्ष 100% निश्चित (Definite) हो, वही सही माना जाता है।** चूंकि यहाँ कवि और चित्रकार के बीच सीधा और अनिवार्य संबंध स्थापित नहीं होता, इसलिए यह निष्कर्ष तार्किक रूप से गलत है।

**निष्कर्ष:**
चूंकि यह निश्चित नहीं है कि चित्रकार होने वाले संवेदनशील लोग कवि भी हैं, इसलिए हम यह निष्कर्ष नहीं निकाल सकते कि "कुछ कवि चित्रकार हैं।" यह केवल एक *संभावना* हो सकती है, लेकिन तार्किक *सत्य* नहीं।'),
  (N'HI_033', N'एक ट्रेन दिल्ली से सुबह 6:00 बजे 60 किमी/घंटा की चाल से चलती है। दूसरी ट्रेन उसी पटरी पर उसी दिशा में सुबह 8:00 बजे 90 किमी/घंटा की चाल से चलती है। दूसरी ट्रेन पहली ट्रेन को कितने बजे पकड़ लेगी? अपनी गणना दिखाइए।', N'इस समस्या को हल करने के लिए, आइए चरण-दर-चरण गणना करते हैं:

**1. पहली ट्रेन द्वारा सुबह 8:00 बजे तक तय की गई दूरी:**
* पहली ट्रेन सुबह 6:00 बजे चलती है और दूसरी ट्रेन सुबह 8:00 बजे चलती है। 
* इसका मतलब है कि दूसरी ट्रेन के चलने से पहले पहली ट्रेन 2 घंटे चल चुकी है।
* पहली ट्रेन की चाल = 60 किमी/घंटा
* 2 घंटे में तय की गई दूरी = $60 \text{ किमी/घंटा} \times 2 \text{ घंटे} = 120 \text{ किमी}$

**2. सापेक्ष चाल (Relative Speed):**
* दोनों ट्रेनें एक ही दिशा में जा रही हैं, इसलिए उनकी सापेक्ष चाल उनके चालों का अंतर होगी।
* पहली ट्रेन की चाल = 60 किमी/घंटा
* दूसरी ट्रेन की चाल = 90 किमी/घंटा
* सापेक्ष चाल = $90 - 60 = 30 \text{ किमी/घंटा}$

**3. पकड़ने में लगा समय:**
* दूसरी ट्रेन को पहली ट्रेन द्वारा बनाई गई 120 किमी की दूरी को तय करना होगा।
* समय = $\frac{\text{दूरी}}{\text{सापेक्ष चाल}}$
* समय = $\frac{120 \text{ किमी}}{30 \text{ किमी/घंटा}} = 4 \text{ घंटे}$

**4. मिलने का समय:**
* दूसरी ट्रेन सुबह 8:00 बजे चली थी।
* उसके चलने के 4 घंटे बाद वह पहली ट्रेन को पकड़ लेगी।
* समय = सुबह 8:00 बजे + 4 घंटे = **दोपहर 12:00 बजे**

**उत्तर:**
दूसरी ट्रेन पहली ट्रेन को **दोपहर 12:00 बजे** पकड़ लेगी।'),
  (N'HI_034', N'एक कमरे में दो दरवाज़े हैं: एक आज़ादी की ओर जाता है और दूसरा ख़तरे की ओर। हर दरवाज़े पर एक पहरेदार खड़ा है। एक पहरेदार हमेशा सच बोलता है और दूसरा हमेशा झूठ, पर आपको नहीं पता कि कौन-सा कैसा है। आप किसी एक पहरेदार से सिर्फ़ एक प्रश्न पूछ सकते हैं। सुरक्षित दरवाज़ा चुनने के लिए आप क्या पूछेंगे, और वह प्रश्न काम क्यों करता है?', N'यह बहुत प्रसिद्ध और मज़ेदार पहेली है! सुरक्षित दरवाज़ा (आज़ादी का दरवाज़ा) ढूँढने के लिए आपको किसी भी एक पहरेदार से यह प्रश्न पूछना होगा:

**प्रश्न:** 
> **"अगर मैं दूसरे पहरेदार से यह पूछूँ कि आज़ादी का दरवाज़ा कौन-सा है, तो वह मुझे कौन-सा दरवाज़ा बताएगा?"**

---

### यह प्रश्न काम क्यों करता है? (स्पष्टीकरण)

इस पहेली की खूबी यह है कि यह सच बोलने वाले और झूठ बोलने वाले दोनों को **एक जैसा (झूठा) जवाब देने के लिए मजबूर** कर देती है। आइए इसे दोनों स्थितियों में समझकर देखते हैं:

मान लेते हैं कि **दरवाज़ा A** आज़ादी की ओर जाता है और **दरवाज़ा B** खतरे की ओर।

**स्थिति 1: जिससे आप पूछ रहे हैं, वह हमेशा सच बोलने वाला पहरेदार है।**
*   सच बोलने वाला पहरेदार जानता है कि दूसरा पहरेदार (झूठा) हमेशा **झूठ** बोलता है।
*   इसलिए, जब आप उससे पूछेंगे कि दूसरा पहरेदार क्या कहेगा, तो वह ईमानदारी से आपको बताएगा कि दूसरा पहरेदार **खतरे का दरवाज़ा (B)** बताएगा। 
*   **परिणाम:** आपको **खतरे का दरवाज़ा (B)** बताया जाएगा, जिसका मतलब है कि आपको इसके **विपरीत (दरवाज़ा A)** चुनना चाहिए।

**स्थिति 2: जिससे आप पूछ रहे हैं, वह हमेशा झूठ बोलने वाला पहरेदार है।**
*   यह पहरेदार जानता है कि दूसरा पहरेदार (सच्चा) हमेशा **सच** बोलता है।
*   लेकिन चूँकि यह खुद झूठ बोलता है, इसलिए यह सच को छुपाएगा और कहेगा कि दूसरा पहरेदार **खतरे का दरवाज़ा (B)** बताएगा (जबकि असल में दूसरा पहरेदार आज़ादी का दरवाज़ा बताता)।
*   **परिणाम:** यहाँ भी आपको **खतरे का दरवाज़ा (B)** ही बताया जाएगा, जिसका मतलब है कि यहाँ भी आपको इसके **विपरीत (दरवाज़ा A)** ही चुनना है।

### निष्कर्ष:
दोनों ही स्थितियों में, पहरेदार जो भी दरवाज़ा बताएगा, **आपको उससे ठीक दूसरा (विपरीत) दरवाज़ा चुनना है।** इस तरह आप हमेशा आज़ादी के सुरक्षित दरवाज़े तक पहुँच जाएंगे!'),
  (N'HI_035', N'इस श्रृंखला में अगली संख्या क्या होगी: 3, 8, 15, 24, 35, ...? वह नियम भी बताइए जिससे यह श्रृंखला बनती है।', N'इस श्रृंखला में अगली संख्या **48** होगी।

**नियम (Pattern):**

इस श्रृंखला को दो अलग-अलग तरीकों से समझा जा सकता है:

**तरीका 1 (संख्याओं के बीच का अंतर):**
प्रत्येक अगली संख्या में जुड़ने वाला अंतर 2 से बढ़ रहा है (विषय संख्याएं/विषम संख्याएं):
* 3 + **5** = 8
* 8 + **7** = 15
* 15 + **9** = 24
* 24 + **11** = 35
* 35 + **13** = **48** *(चूँकि पिछला अंतर 11 था, अगला अंतर 13 होगा)*

**तरीका 2 (बीजीय सूत्र - Algebraic Formula):**
श्रृंखला का प्रत्येक पद $n^2 + 2n$ के रूप में है ( जहाँ $n$ पदों की संख्या 1, 2, 3... है):
* $(1^2 + 2 \times 1) = 1 + 2 = 3$
* $(2^2 + 2 \times 2) = 4 + 4 = 8$
* $(3^2 + 2 \times 3) = 9 + 6 = 15$
* $(4^2 + 2 \times 4) = 16 + 8 = 24$
* $(5^2 + 2 \times 5) = 25 + 10 = 35$
* **छठी संख्या:** $(6^2 + 2 \times 6) = 36 + 12 =$ **48**

अतः, अगली संख्या **48** है।'),
  (N'HI_036', N'रीना सोनू से लंबी है। मोहन रीना से लंबा है। गीता सोनू से छोटी है। इन चारों को सबसे लंबे से सबसे छोटे के क्रम में लिखिए।', N'इन चारों को सबसे लंबे से सबसे छोटे के क्रम में इस प्रकार लिखा जाएगा:

**मोहन > रीना > सोनू > गीता**

**स्पष्टीकरण:**
1. मोहन, रीना से लंबा है और रीना सोनू से लंबी है, इसलिए **मोहन** सबसे लंबा है।
2. रीना, सोनू से लंबी है।
3. सोनू, गीता से लंबा है (क्योंकि गीता सोनू से छोटी है)।
4. **गीता** सबसे छोटी है। 

अतः सबसे लंबे से सबसे छोटे का क्रम हुआ: **मोहन, रीना, सोनू, गीता।**'),
  (N'HI_037', N'क्या यह तर्क तार्किक रूप से वैध है? “यदि कोई छात्र रोज़ पढ़ता है, तो वह परीक्षा में पास होता है। राजू रोज़ नहीं पढ़ता। इसलिए राजू परीक्षा में पास नहीं होगा।” कारण सहित समझाइए।', N'**नहीं, यह तर्क तार्किक रूप से वैध (Logically Valid) नहीं है।** 

यह औपचारिक तर्कशास्त्र (Formal Logic) में एक बहुत प्रसिद्ध तार्किक भ्रम (Logical Fallacy) है, जिसे **"अहेतुुक खंडन" (Fallacy of Denying the Antecedent)** कहा जाता है।

आइए इसे कारण सहित समझते हैं:

### 1. तर्क की संरचना (Structure of the Argument)
इस तर्क को प्रतीकात्मक रूप में इस प्रकार लिखा जा सकता है:
* **नियम (Premise 1):** यदि $P$ (रोज़ पढ़ता है), तो $Q$ (पास होता है)।
* **तथ्य (Premise 2):** $P$ नहीं है (राजू रोज़ नहीं पढ़ता)।
* **निष्कर्ष (Conclusion):** इसलिए, $Q$ नहीं है (राजू पास नहीं होगा)।

### 2. कारण कि यह अवैध क्यों है (Why it is Invalid)
तर्क का नियम यह कहता है कि यदि छात्र रोज़ पढ़ेगा, तो वह **निश्चित रूप से** पास होगा। लेकिन यह नियम यह **नहीं** कहता कि पास होने का **केवल और केवल एकमात्र तरीका** रोज़ पढ़ना ही है। 

संभव है कि राजू ने परीक्षा के एक दिन पहले मैराथन स्टडी की हो, या उसके पास कोई अन्य स्रोत (जैसे पिछले साल के पेपर या शॉर्टकट) हों, जिनकी मदद से वह बिना रोज़ पढ़े भी परीक्षा में पास हो गया हो। 

चूँकि नियम में यह नहीं कहा गया है कि "केवल" रोज़ पढ़ने वाले ही पास होंगे, इसलिए पहले कथन के आधार पर यह निष्कर्ष निकालना तार्किक रूप से गलत है कि रोज़ न पढ़ने वाला व्यक्ति पास **नहीं** हो सकता।

### 3. एक और उदाहरण से समझें:
* **नियम:** "यदि बारिश होती है, तो सड़क गीली हो जाती है।"
* **तथ्य:** "आज बारिश नहीं हुई।"
* **गलत निष्कर्ष:** "इसलिए, सड़क गीली नहीं है।" 
*(यह निष्कर्ष गलत है क्योंकि सड़क किसी अन्य कारण से भी—जैसे नगर निगम के पानी डालने से—गीली हो सकती है।)*

### निष्कर्ष:
चूँकि दी गई जानकारी के आधार पर यह पूरी तरह संभव है कि राजू बिना रोज़ पढ़े भी पास हो जाए, इसलिए यह निष्कर्ष अनिवार्य रूप से सत्य नहीं है। इसलिए, **यह तर्क तार्किक रूप से अवैध (Invalid) है।**'),
  (N'HI_038', N'एक किसान के पास 15 गायें हैं। 7 को छोड़कर बाकी सब बिक गईं। उसके पास कितनी गायें बचीं? उत्तर कैसे निकाला, यह भी बताइए।', N'किसान के पास **7 गायें** बची हैं। 

**उत्तर निकालने का तरीका:**

पहेली को ध्यान से पढ़िए: *"7 को छोड़कर बाकी सब बिक गईं।"* 

इसका मतलब यह है कि जिन 7 गायों को "छोड़ा" (यानी, जिन्हें नहीं बेचा गया) वे किसान के पास ही सुरक्षित हैं। बाकी की (15 - 7 = 8) गायें बिक गईं। 

इसलिए, किसान के पास **7 गायें** बची हैं।'),
  (N'HI_039', N'दो निष्पक्ष पासे एक साथ फेंके गए। दोनों पर आई संख्याओं का योग 8 होने की प्रायिकता क्या है? उत्तर भिन्न के रूप में दीजिए और चरण भी दिखाइए।', N'दो निष्पक्ष पासे (fair dice) एक साथ फेंकने पर योग 8 आने की प्रायिकता ज्ञात करने के चरण नीचे दिए गए हैं:

**चरण 1: कुल संभावित परिणामों (Total possible outcomes) की संख्या ज्ञात करना**
जब दो पासे फेंके जाते हैं, तो प्रत्येक पासे पर 1 से 6 तक कोई भी संख्या आ सकती है।
कुल संभावित परिणाम = $6 \times 6 = 36$

**चरण 2: अनुकूल परिणामों (Favorable outcomes) की संख्या ज्ञात करना**
हमें दोनों पासों पर आई संख्याओं का योग 8 चाहिए। ऐसे सभी संभावित जोड़े (pairs) निम्नलिखित हैं:
1. (2, 6) क्योंकि $2 + 6 = 8$
2. (3, 5) क्योंकि $3 + 5 = 8$
3. (4, 4) क्योंकि $4 + 4 = 8$
4. (5, 3) क्योंकि $5 + 3 = 8$
5. (6, 2) क्योंकि $6 + 2 = 8$

इन अनुकूल परिणामों की कुल संख्या = 5

**चरण 3: प्रायिकता की गणना करना**
प्रायिकता (Probability) का सूत्र होता है:
$$\text{प्रायिकता} = \frac{\text{अनुकूल परिणामों की संख्या}}{\text{कुल संभावित परिणामों की संख्या}}$$

मान रखने पर:
$$\text{प्रायिकता} = \frac{5}{36}$$

**उत्तर:**
दोनों पासों पर आई संख्याओं का योग 8 होने की प्रायिकता **$\frac{5}{36}$** है।'),
  (N'HI_040', N'एक बंद कमरे में एक बल्ब लगा है और कमरे के बाहर तीन स्विच हैं, जिनमें से सिर्फ़ एक ही उस बल्ब से जुड़ा है। आप कमरे के अंदर सिर्फ़ एक बार जा सकते हैं। यह पता लगाने का तरीका बताइए कि कौन-सा स्विच बल्ब से जुड़ा है।', N'यह बहुत ही प्रसिद्ध और मजेदार पहेली है! इसका बहुत ही स्मार्ट और तार्किक समाधान है। इसे हल करने का तरीका नीचे 3 चरणों में दिया गया है:

**चरण 1:** 
कमरे के बाहर रखे तीनों स्विचों को नाम दे दीजिए— **स्विच 1, स्विच 2 और स्विच 3**।

**चरण 2:**
* सबसे पहले **स्विच 1** को ऑन (On) करके लगभग 5 से 10 मिनट के लिए छोड़ दीजिए। 
* इसके बाद, **स्विच 1** को बंद (Off) कर दीजिए और तुरंत **स्विच 2** को ऑन (On) कर दीजिए।
* **स्विच 3** को वैसे ही बंद (Off) रहने दीजिए।

**चरण 3:**
अब आप कमरे के अंदर जाइए और बल्ब को देखिए:

1. **अगर बल्ब जल रहा है:** तो इसका मतलब साफ है कि **स्विच 2** उस बल्ब से जुड़ा है (क्योंकि वह अभी-अभी ऑन किया गया है)।
2. **اگر बल्ब बंद है, लेकिन छूने पर गर्म (Warm/Hot) है:** तो इसका मतलब है कि **स्विच 1** उस बल्ब से जुड़ा है (जिसे आपने थोड़ी देर पहले जलाकर बंद किया था)।
3. **اگر बल्ब बंद है और बिल्कुल ठंडा है:** तो इसका मतलब है कि **स्विच 3** उस बल्ब से जुड़ा है (जिसे आपने कभी छुआ ही नहीं)।

इस तरह आप सिर्फ एक बार कमरे के अंदर जाकर यह पता लगा सकते हैं कि कौन-सा स्विच बल्ब से जुड़ा है!'),
  (N'HI_041', N'हिंदी में ‘आप’, ‘तुम’ और ‘तू’ के प्रयोग में क्या अंतर है? किन परिस्थितियों में किसका प्रयोग उचित माना जाता है? हर एक के लिए एक उदाहरण वाक्य भी दीजिए।', N'हिंदी भाषा में ‘आप’, ‘तुम’ और ‘तू’ तीनों का प्रयोग सामने वाले व्यक्ति को संबोधित करने (सर्वनाम के रूप में) के लिए किया जाता है, लेकिन इनमें **सम्मान (Respect), अपनापन (Intimacy), आयु (Age)** और **सामाजिक स्थिति (Social Status)** का बहुत बड़ा अंतर होता है। 

इन तीनों का सही प्रयोग वक्ता और श्रोता के संबंध पर निर्भर करता है। आइए विस्तार से समझें:

---

### 1. ‘आप’ (Aap) – आदर और औपचारिकता (Honorific / Formal)
* **अंतर:** यह हिंदी का सबसे आदरणीय और शिष्ट संबोधन है। इसका प्रयोग बड़ों, अनजान लोगों, गुरुओं, अधिकारियों और उन सभी लोगों के लिए किया जाता है जिनसे आप औपचारिक दूरी या सम्मान बनाए रखना चाहते हैं। आधुनिक हिंदी में बहुवचन के रूप में एक व्यक्ति के लिए भी ‘आप’ का प्रयोग सम्मानस्वरूप किया जाता है।
* **परिस्थितियाँ:**
  * माता-पिता, शिक्षक या किसी भी बड़े व्यक्ति से बात करते समय।
  * कार्यालय (Office) में सहकर्मियों या बॉस से बात करते समय।
  * किसी अजनबी या ग्राहक से बात करते समय।
* **उदाहरण वाक्य:** 
  > **“आप** कृपया बैठ जाइए, मैं अभी पानी लाता हूँ।”

---

### 2. ‘तुम’ (Tum) – समानता और अपनापन (Informal / Equal)
* **अंतर:** यह मध्यम आदर का सूचक है। इसका प्रयोग बराबरी के लोगों, मित्रों, छोटे भाई-बहनों या ऐसे परिचितों के लिए किया जाता है जिनके साथ आपका आत्मीय संबंध हो। इसमें न तो अत्यधिक औपचारिक सम्मान होता है और न ही अपमान।
* **परिस्थितियाँ:**
  * अपने दोस्तों या सहपाठियों के साथ बात करते समय।
  * अपने से छोटों या उम्र में कम लोगों से बात करते समय (यदि वे बहुत छोटे न हों)।
  * पति-पत्नी आपस में एक-दूसरे के लिए (पारिवारिक परिवेश के अनुसार)।
* **उदाहरण वाक्य:** 
  > **“तुम** कल शाम को मेरे घर आना, हम साथ मिलकर पढ़ाई करेंगे।”

---

### 3. ‘तू’ (Tu) – अति-अपनापन, अधिकार या अनादर (Intimate / Casual / Disrespectful)
* **अंतर:** यह सबसे अधिक अंतरंग (Intimate) संबोधन है, लेकिन इसका प्रयोग बहुत संभलकर करना चाहिए। संदर्भ के अनुसार इसके दो अर्थ निकलते हैं: 
  1. **गहरा प्रेम या अधिकार:** भगवान के प्रति भक्ति में, बहुत गहरे मित्रों में, या माता-पिता द्वारा अपनी संतान के प्रति।
  2. **क्रोध या अनादर:** किसी का अपमान करने के लिए या जब कोई व्यक्ति सामने वाले को अपने से बहुत तुच्छ समझे।
* **परिस्थितियाँ:**
  * ईश्वर की प्रार्थना या भजन में (जैसे- "तू ही राम है, तू ही रहीम है")।
  * बहुत ही पक्के और जिगरी दोस्तों के बीच (जहाँ बुरा न माना जाए)।
  * गुस्से में किसी से झगड़ा करते समय (जो कि अशिष्टता मानी जाती है)।
  * छोटे बच्चों या बहुत छोटे पालतू जानवरों के प्रति।
* **उदाहरण वाक्य:** 
  > **“तू** फिक्र मत कर, मैं हर मुश्किल वक्त में तेरे साथ हूँ।” (यहाँ गहरे मित्र का भाव है)

---

### संक्षेप में कहें तो:
* **‘आप’** = सम्मान और दूरी (Respect)
* **‘तुम’** = अपनापन और बराबरी (Equality)
* **‘तू’** = अति-घनिष्ठता या कभी-कभी अनादर (Intimacy/Disrespect)'),
  (N'HI_042', N'इस वाक्य को देखिए: ‘कल मीटिंग में ज़रा प्रेज़ेंटेशन डिलीवर कर देना और डेडलाइन मिस मत करना।’ इसमें किस तरह की भाषा का प्रयोग हुआ है? इसे बिना किसी अंग्रेज़ी शब्द के औपचारिक हिंदी में लिखिए, और बताइए कि नया वाक्य रोज़मर्रा की बातचीत में कितना स्वाभाविक लगेगा।', N'दिए गए वाक्य—**‘कल मीटिंग में ज़रा प्रेज़ेंटेशन डिलीवर कर देना और डेडलाइन मिस मत करना।’**—में **अनौपचारिक (Informal)** और **कार्यालयी हिंग्लिश (Office Hinglish)** भाषा का प्रयोग किया गया है। इसमें बातचीत की सहज शैली है और अंग्रेज़ी के आम शब्दों (मीटिंग, प्रेज़ेंटेशन, डिलीवर, डेडलाइन, मिस) का धड़ल्ले से इस्तेमाल हुआ है, जो कॉर्पोरेट संस्कृति में आम है।

### 1. बिना किसी अंग्रेज़ी शब्द के औपचारिक हिंदी अनुवाद:

> **"कल की बैठक में कृपया अपनी प्रस्तुति दे दीजिएगा और समय-सीमा का ध्यान रखिएगा।"**
*(या अधिक सख्त रूप में: "कल की बैठक में अपनी प्रस्तुति समय पर प्रस्तुत करें और अंतिम तिथि से पहले कार्य पूरा करना सुनिश्चित करें।")*

---

### 2. रोज़मर्रा की बातचीत में नए वाक्य की स्वाभाविकता:

यह नया औपचारिक हिंदी वाक्य रोज़मर्रा की कॉर्पोरेट या दफ़्तर की बातचीत में **कम स्वाभाविक** और थोड़ा **कृत्रिम (Artificial)** लगेगा। 

इसके कारण निम्नलिखित हैं:
* **दफ़्तरों की कामकाजी संस्कृति:** आज के कॉर्पोरेट और पेशेवर माहौल में ''मीटिंग'', ''प्रेज़ेंटेशन'' और ''डेडलाइन'' जैसे शब्द इतने घुल-मिल गए हैं कि लोग इन्हें हिंदी शब्दों से ज्यादा सहज मानते हैं। 
* **बोलचाल का लहजा:** आम बोलचाल में कोई सहकर्मी अपने साथी से यह नहीं कहेगा— *"कृपया अपनी प्रस्तुति दे दीजिएगा और समय-सीमा का ध्यान रखिएगा।"* यह वाक्य किसी लिखित आदेश (Circular) या बहुत ही औपचारिक शासकीय पत्र जैसा प्रतीत होता है। 

**निष्कर्ष:** यद्यपि यह नया वाक्य व्याकरण की दृष्टि से पूर्णतः शुद्ध और औपचारिक है, फिर भी रोज़मर्रा की बोलचाल में यह बहुत औपचारिकता से लैस और भारी-भरकम महसूस होगा।'),
  (N'HI_043', N'‘नौ दो ग्यारह होना’ और ‘आँखों का तारा’ मुहावरों का क्या अर्थ है? हर एक का एक वाक्य में प्रयोग करके दिखाइए।', N'इन दोनों मुहावरों के अर्थ और वाक्य प्रयोग नीचे दिए गए हैं:

**1. नौ दो ग्यारह होना**
* **अर्थ:** भाग जाना या गायब हो जाना।
* **वाक्य प्रयोग:** पुलिस को आते देख चोर पलक झपकते ही **नौ दो ग्यारह हो गया**।

**2. आँखों का तारा**
* **अर्थ:** बहुत प्यारा होना या अत्यधिक प्रिय होना।
* **वाक्य प्रयोग:** छोटा बेटा होने के कारण रोहन अपने माता-पिता की **आँखों का तारा** है।'),
  (N'HI_044', N'मेरे एक सहकर्मी के पिताजी का निधन हो गया है। उन्हें भेजने के लिए हिंदी में एक संक्षिप्त शोक-संदेश लिखिए जो औपचारिक भी हो और आत्मीय भी।', N'अपने सहकर्मी को भेजने के लिए यहाँ एक संक्षिप्त, औपचारिक और आत्मीय शोक-संदेश दिया गया है:

> **"प्रिय [सहकर्मी का नाम],**
> 
> **आपके आदरणीय पिताजी के अचानक निधन का समाचार सुनकर मुझे अत्यंत दुःख हुआ। इस कठिन समय में मेरी गहरी संवेदनाएं आपके और आपके परिवार के साथ हैं।**
> 
> **ईश्वर दिवंगत आत्मा को अपने श्रीचरणों में स्थान दें और आप सभी को यह असीम दुःख सहने की शक्ति प्रदान करें।**
> 
> **ॐ शांति!**
> 
> **– [आपका नाम]"**

*(नोट: brackets `[ ]` में उपयुक्त नाम भर लें।)*'),
  (N'HI_045', N'मुझे 18 लाख रुपये सालाना का पैकेज मिला है। इसे अंतरराष्ट्रीय (मिलियन वाली) अंक-प्रणाली में कैसे लिखा जाएगा, और इसके हिसाब से कर से पहले मासिक राशि कितनी बनती है?', N'बधाई हो! ₹18,000,000 (1.8 करोड़) नहीं, बल्कि **₹18 लाख** का पैकेज अंतरराष्ट्रीय प्रणाली में और कर (Tax) से पहले मासिक राशि के रूप में इस प्रकार लिखा और कैलकुलेट किया जाएगा:

### 1. अंतरराष्ट्रीय (मिलियन वाली) अंक-प्रणाली में:
भारत में हम लाख और करोड़ का उपयोग करते हैं, लेकिन अंतरराष्ट्रीय प्रणाली में **मिलियन (Million)** का उपयोग होता है। 
* 1 मिलियन = 10 लाख (1,000,000)

चूंकि आपका पैकेज 18 लाख रुपये है, इसलिए इसे अंतरराष्ट्रीय प्रणाली में इस प्रकार लिखा जाएगा:
* **1.8 मिलियन रुपये** (या अंकों में: **1.8M INR** या **1,800,000**)

*(नोट: अगर आपका पैकेज 1 करोड़ 80 लाख यानी 1.8 करोड़ है, तो उसे अंतरराष्ट्रीय प्रणाली में 18 मिलियन या 18M रुपये लिखा जाएगा। लेकिन आपके सवाल में "18 लाख" लिखा है, इसलिए यह 1.8 मिलियन है।* **संशोधन:** *चूंकि 1 लाख = 0.1 मिलियन होता है, इसलिए 18 लाख = **1.8 मिलियन** हुआ।)*

---

### 2. कर (Tax) से पहले मासिक राशि (Gross Monthly Salary):
कर (TDS/Tax) कटने से पहले की राशि को **ग्रॉस सैलरी (Gross Salary)** कहते हैं। 

इसे निकालने के लिए सालाना पैकेज को 12 महीनों से विभाजित (divide) किया जाता है:

* **सालाना पैकेज:** ₹18,00,000
* **महीनों की संख्या:** 12
* **मासिक राशि:** ₹18,00,000 ÷ 12 = **₹1,50,000 (डेढ़ लाख रुपये प्रति माह)**

अतः, टैक्स से पहले आपकी मासिक आय **₹1.5 लाख** होगी। (इसमें से इनकम टैक्स और अन्य कटौतियों के बाद जो राशि आपके हाथ में आएगी, उसे ''इन-हैंड सैलरी'' कहा जाएगा)।'),
  (N'HI_046', N'हिंदी में ‘कल’ शब्द का क्या अर्थ है? ‘कल मैं दिल्ली गया था’ और ‘कल मैं दिल्ली जाऊँगा’ — इन दोनों वाक्यों में अर्थ कैसे तय होता है, और इससे हिंदी सीखने वाले विदेशियों को क्या परेशानी हो सकती है?', N'हिंदी में **‘कल’** शब्द बहुत ही रोचक और महत्वपूर्ण है, क्योंकि इसके एक से अधिक अर्थ होते हैं और संदर्भ (Context) के बिना इसका सही अर्थ समझना असंभव है। 

आइए आपके द्वारा पूछे गए तीनों बिंदुओं पर विस्तार से चर्चा करते हैं:

---

### 1. हिंदी में ‘कल’ शब्द का अर्थ क्या है?

सामान्य बोलचाल में ‘कल’ के दो मुख्य अर्थ होते हैं:
1. **बीता हुआ दिन (Yesterday)** - जो दिन अभी-अभी निकल गया है।
2. **आने वाला दिन (Tomorrow)** - जो दिन कल आएगा।

इसके अलावा, ‘कल’ के कुछ अन्य साहित्यिक या तकनीकी अर्थ भी होते हैं (जैसे- मशीन, पूर्णिमा के अलावा की तिथि, या बीता हुआ एक और पिछला दिन), लेकिन दैनिक जीवन में इसका उपयोग समय (Time) के संदर्भ में ही सबसे ज्यादा होता है।

---

### 2. दोनों वाक्यों में अर्थ कैसे तय होता है?

‘कल’ का अर्थ हमेशा वाक्य में प्रयुक्त **क्रिया (Verb) के काल (Tense)** से तय होता है। क्रिया ही यह बताती है कि ‘कल’ बीते हुए समय की बात कर रहा है या आने वाले समय की।

* **वाक्य 1:** *“कल मैं दिल्ली गया था।”*
  * **विश्लेषण:** यहाँ **‘गया था’** क्रिया भूतकाल (Past Tense) को दर्शाती है। 
  * **नतीजा:** इससे यह स्वतः स्पष्ट हो जाता है कि यहाँ ‘कल’ का अर्थ **Yesterday (बीता हुआ कल)** है।

* **वाक्य 2:** *“कल मैं दिल्ली जाऊँगा।”*
  * **विश्लेषण:** यहाँ **‘जाऊँगा’** क्रिया भविष्यकाल (Future Tense) को दर्शाती है।
  * **नतीजा:** इससे यह स्पष्ट हो जाता है कि यहाँ ‘कल’ का अर्थ **Tomorrow (आने वाला कल)** है।

संक्षेप में कहें तो, हिंदी वक्ता या श्रोता वाक्य के अंत में लगी क्रिया को देखकर यह समझ जाता है कि ‘कल’ भूतकाल का है या भविष्यकाल का।

---

### 3. इससे हिंदी सीखने वाले विदेशियों को क्या परेशानी हो सकती है?

जो लोग हिंदी को विदेशी भाषा के रूप में सीखते हैं, उनके लिए ‘कल’ शब्द भ्रम (Confusion) का एक बहुत बड़ा स्रोत है। उन्हें निम्नलिखित परेशानियाँ आ सकती हैं:

1. **एक शब्द, दो विपरीत अर्थ (Ambiguity):** 
   अंग्रेजी या कई अन्य यूरोपीय भाषाओं में बीते हुए कल के लिए ''Yesterday'' और आने वाले कल के लिए ''Tomorrow'' जैसे दो अलग-अलग शब्द होते हैं। लेकिन हिंदी में एक ही शब्द होने के कारण विदेशियों को शुरुआती दौर में यह अटपटा लगता है कि एक ही शब्द का इस्तेमाल पास्ट और फ्यूचर दोनों के लिए कैसे हो सकता है।

2. **क्रिया और समय का तालमेल बिठाने में कठिनाई:**
   जब कोई विदेशी छात्र वाक्य बनाता है, तो कई बार वह ‘कल’ और क्रिया का काल (Tense) मिलाना भूल जाता है। जैसे, वह गलती से बोल सकता है: *“कल मैं दिल्ली गया था जाऊँगा”* या क्रिया पर ध्यान न देने के कारण वह समझ नहीं पाता कि वक्ता ने बीते हुए कल की बात की या आने वाले की।

3. **संभाषण (Conversation) में गलतफहमी:**
   यदि कोई विदेशी किसी भारतीय से बात कर रहा है और वक्ता ने जल्दी में क्रिया स्पष्ट नहीं की, तो विदेशी श्रोता के लिए यह समझना मुश्किल हो जाता है कि घटना कल (बीते हुए) हुई थी या कल (आने वाले) होगी। इससे समय को लेकर बड़ी गलतफहमी (Misunderstanding) हो सकती है (जैसे मीटिंग या यात्रा के दिन को लेकर)।

### समाधान (विदेशी छात्रों के लिए टिप):
हिंदी शिक्षकों द्वारा विदेशियों को यह सलाह दी जाती है कि वे अकेले ‘कल’ पर निर्भर न रहें, बल्कि इसके साथ अतिरिक्त शब्द जोड़ें—जैसे बीते हुए कल के लिए **‘बीता हुआ कल’** या **‘कल (जो निकल गया)’** और आने वाले कल के लिए **‘आने वाला कल’**। साथ ही, हमेशा वाक्य की क्रिया (Verb) पर ध्यान दें।'),
  (N'HI_047', N'हिंदी में ‘चाचा’, ‘मामा’, ‘फूफा’ और ‘मौसा’ के बीच क्या फ़र्क है? इन सब रिश्तों के लिए अंग्रेज़ी का सिर्फ़ ‘uncle’ शब्द काफ़ी क्यों नहीं पड़ता?', N'भारतीय संस्कृति और पारिवारिक व्यवस्था में रिश्तों की बारीकी और अपनापन बहुत मायने रखता है। यही वजह है कि हिंदी और अन्य भारतीय भाषाओं में हर रिश्ते के लिए एक खास शब्द है, जबकि अंग्रेज़ी में कई रिश्तों को एक ही शब्द में समेट दिया जाता है।

आपके सवाल के दोनों हिस्सों को विस्तार से समझते हैं:

### 1. ‘चाचा’, ‘मामा’, ‘फूफा’ और ‘मौसा’ में क्या फ़र्क है?

ये चारों ही रिश्ते ‘अंकल’ (Uncle) की श्रेणी में आते हैं, लेकिन ये तय करते हैं कि वे व्यक्ति आपके परिवार में किस तरह से जुड़े हैं:

*   **चाचा:** पिता के छोटे भाई (Younger brother of the father). अगर वे पिता से बड़े हैं, तो उन्हें **‘ताऊ’** कहा जाता है।
*   **मामा:** माँ के भाई (Mother''s brother). यानी आपकी ननिहाल पक्ष से रिश्ता।
*   **फूफा:** बुआ के पति (Husband of the father''s sister). यानी पिता की बहन के पति।
*   **मौसा:** मौसी के पति (Husband of the mother''s sister). यानी माँ की बहन के पति।

---

### 2. इन रिश्तों के लिए अंग्रेज़ी का सिर्फ़ ‘uncle’ काफ़ी क्यों नहीं पड़ता?

अंग्रेज़ी का शब्द **''Uncle''** बहुत व्यापक (broad) है। यह एक ही शब्द में पिता के भाई, माँ के भाई, बुआ के पति, मौसी के पति और यहाँ तक कि कभी-कभी दूर के रिश्तेदारों या माता-पिता के दोस्तों को भी कवर कर लेता है। 

लेकिन यह शब्द हिंदी भाषियों के लिए "काफ़ी" इसलिए नहीं पड़ता क्योंकि:

1.  **रक्त संबंध (Blood Relation) बनाम वैवाहिक संबंध (By Marriage):** 
    भारतीय समाज में खून के रिश्ते और शादी के बाद बनने वाले रिश्तों में अंतर होता है। ‘चाचा’ और ‘मामा’ आपके खून के रिश्ते (Blood relatives) हैं, जबकि ‘फूफा’ और ‘मौसा’ परिवार में विवाह के जरिए आए हैं। हिंदी इन दोनों में साफ फर्क करती है।

2.  **मातृ पक्ष (Maternal) और पितृ पक्ष (Paternal) का महत्व:** 
    भारतीय परिवारों में माँ का परिवार (ननिहाल) और पिता का परिवार (दादाल) दोनों की सामाजिक और भावनात्मक भूमिका अलग होती है। ‘चाचा’ पिता के घर से हैं, जबकि ‘मामा’ माँ के घर से हैं। अंग्रेज़ी का ‘Uncle’ यह नहीं बताता कि वह व्यक्ति माँ की तरफ से है या पिता की तरफ से।

3.  **सम्मान और अपनापन:** 
    भारतीय संस्कृति में रिश्तों के नाम सिर्फ संबोधन नहीं हैं, बल्कि वे उस रिश्ते की मर्यादा, अधिकार और स्नेह को भी तय करते हैं। मामा का रिश्ता और फूफा का रिश्ता निभाने के तरीके और भावनाएं पारंपरिक रूप से अलग होती हैं, इसलिए उनके लिए अलग शब्द होना स्वाभाविक और जरूरी है।

**निष्कर्ष:** 
अंग्रेज़ी भाषा में रिश्तों के नामकरण का दायरा सीमित है, जबकि भारतीय भाषाओं में रिश्तों की गर्माहट और उनकी पहचान को बनाए रखने के लिए हर रिश्ते का एक विशिष्ट नाम दिया गया है। यही कारण है कि ‘Uncle’ कहने से वह अपनापन और सटीक जानकारी नहीं मिलती जो ‘चाचा’, ‘मामा’, ‘फूफा’ या ‘मौसा’ कहने से मिलती है।'),
  (N'HI_048', N'‘सब्ज़ी’, ‘तरकारी’ और ‘भाजी’ — ये शब्द भारत के किन-किन क्षेत्रों में ज़्यादा प्रचलित हैं, और क्या इनके अर्थ में कोई बारीक फ़र्क है?', N'भारत में **‘सब्ज़ी’**, **‘तरकारी’** और **‘भाजी’** — ये तीनों ही शब्द पके हुए या कच्चे खाद्य पदार्थों (Vegetables) के लिए उपयोग किए जाते हैं, लेकिन इनके प्रयोग के क्षेत्र और संदर्भ (Context) में कुछ अंतर हैं। 

आइए इसे विस्तार से समझते हैं:

### 1. ये शब्द भारत के किन क्षेत्रों में ज़्यादा प्रचलित हैं?

* **सब्ज़ी (Sabzi):** 
  * **क्षेत्र:** यह उत्तर भारत (उत्तर प्रदेश, बिहार, हरियाणा, पंजाब, दिल्ली, मध्य प्रदेश, राजस्थान आदि) में सबसे अधिक प्रचलित शब्द है। 
  * **प्रचलन:** आज के समय में यह हिंदी भाषी क्षेत्रों में सबसे आम और सार्वभौमिक (Universal) शब्द बन गया है।

* **तरकारी (Tarkari):** 
  * **क्षेत्र:** यह शब्द मुख्य रूप से **पूर्वी भारत** (पश्चिम बंगाल, असम, ओडिशा) और **मध्य भारत** के कुछ हिस्सों में बोला जाता है। 
  * **विशेषता:** बंगाल में इसे ''तरकारी'' या ''तरकारीर'' कहा जाता है। इसके अलावा, पुराने दौर में या औपचारिक हिंदी में भी इसका बहुत उपयोग होता था। आज भी ग्रामीण या पारंपरिक परिवारों में इसका चलन है।

* **भाजी (Bhaji):** 
  * **क्षेत्र:** यह मुख्य रूप से **महाराष्ट्र (मराठी भाषी क्षेत्र)**, **कर्नाटक**, **गोवा**, और दक्षिण गुजरात में बहुत प्रचलित है। 
  * **प्रचलन:** दक्षिण भारत के कुछ हिस्सों (जैसे आंध्र प्रदेश और तेलंगाना) में भी सब्ज़ी को ''पापड़ू'' या ''कूरा'' कहा जाता है, लेकिन ''भाजी'' शब्द का सीधा संबंध मराठी संस्कृति से है।

---

### 2. क्या इनके अर्थ में कोई बारीक फ़र्क है?

हाँ, भले ही तीनों का मतलब सब्ज़ी होता है, लेकिन इनके प्रयोग में कुछ सूक्ष्म (Subtle) अंतर हैं:

* **''सब्ज़ी'' का व्यापक अर्थ:** 
  आज के समय में ''सब्ज़ी'' एक व्यापक शब्द है। आलू, गोभी, भिंडी से लेकर किसी भी तरह की पकी हुई या कच्ची सब्ज़ी को ''सब्ज़ी'' कह दिया जाता है। इसके अलावा, ग्रेवी वाले व्यंजन (जैसे पनीर की सब्ज़ी) के लिए भी यही शब्द मुख्य रूप से इस्तेमाल होता है।

* **''तरकारी'' का पारंपरिक अर्थ:** 
  ''तरकारी'' शब्द थोड़ा पुराना (Traditional) और काव्यात्मक लगता है। कई जगहों पर कच्चे साग-सब्ज़ी के लिए ''तरकारी'' शब्द का प्रयोग तब किया जाता है जब वे बाज़ार से लाई जाती हैं या खेत में उगाई जाती हैं (जैसे- "बाज़ार से ताज़ा तरकारी लाए हैं")।

* **''भाजी'' की विशिष्टता:** 
  महाराष्ट्र और दक्षिण में ''भाजी'' शब्द के दो अर्थ हो सकते हैं:
  1. **सामान्य सब्ज़ी:** जैसे ''बटाट्याची भाजी'' (आलू की सब्ज़ी)।
  2. **तली हुई या सूखी चीज़ें:** उत्तर भारत में जिसे ''पकोड़े'' या ''फ्रिटर'' कहते हैं, उसे भी कई बार ''भाजी'' कहा जाता है (जैसे- कांदा भाजी यानी प्याज़ के पकोड़े)। इसके अलावा, प्रसिद्ध मुंबईया व्यंजन **''पाव भाजी''** में ''भाजी'' का अर्थ मैश की हुई मसालेदार मिश्रित सब्ज़ी से है।

### निष्कर्ष:
संक्षेप में कहें तो, भौगोलिक रूप से **उत्तर भारत में ''सब्ज़ी''**, **पूर्व में ''तरकारी''**, और **पश्चिम/दक्षिण-पश्चिम (विशेषकर महाराष्ट्र) में ''भाजी''** प्रधान शब्द हैं। अर्थ के स्तर पर ये तीनों एक ही थाली के चट्टे-बट्टे हैं, बस ज़बान और संस्कृति का फ़र्क है!'),
  (N'HI_049', N'दोस्त ने व्हाट्सऐप पर लिखा: ‘वाह भाई, आज तो टाइम पर आ गए, लगता है सूरज पश्चिम से निकला है!’ यह तारीफ़ है या ताना? इसे कैसे पहचानें, और मुझे क्या जवाब देना चाहिए?', N'यह **ताना (Sarcasm/Taunt)** है, न कि कोई असली तारीफ़। इसे आमतौर पर **''व्यंग्य''** कहा जाता है, जहाँ शब्दों का अर्थ उल्टा होता है। 

आइए इसे पहचानते हैं और इसका सही जवाब कैसे दें, यह समझते हैं:

### यह ताना क्यों है? इसके संकेत:
1. **विपरीत परिस्थिति:** अगर आप अक्सर लेट (देर से) पहुंचते हैं और आज अचानक समय पर पहुँच गए, तो दोस्त ने इस बात पर जोर देने के लिए यह बात कही।
2. **लोकोक्ति का प्रयोग:** "सूरज पश्चिम से निकलना" एक मुहावरा है, जिसका मतलब होता है—*"कोई ऐसा असंभव काम होना जो कभी नहीं होता।"* इसका मतलब है कि आपका समय पर आना दोस्त के लिए किसी चमत्कार से कम नहीं है।

---

### अब आपको क्या जवाब देना चाहिए?
इसका जवाब पूरी तरह इस बात पर निर्भर करता है कि आप माहौल को हल्का रखना चाहते हैं या दोस्त के ताने का मज़ाकिया अंदाज़ में जवाब देना चाहते हैं। यहाँ कुछ बेहतरीन विकल्प हैं:

#### 1. मज़ाकिया और हाजिरजवाबी (Best Option)
* *"हाहा, बस भाई! आज GPS ने सही रास्ता दिखा दिया था, कल से फिर अपनी पुरानी स्पीड पर आ जाऊंगा।"*
* *"अरे नहीं-नहीं, आज अलार्म ने गलती से सही टाइम पर जगा दिया था।"*
* *"सूरज पश्चिम से नहीं निकला भाई, बस आज मैंने ठान लिया था कि तुम्हारी हैरानी देखने लायक होगी!"*

#### 2. अपनी गलती स्वीकारते हुए (Humorous Acceptance)
* *"मान Yea बात! कभी-कभी चमत्कार भी हो जाते हैं।"*
* *"सुधर रहा हूँ भाई, धीरे-धीरे ही सही!"*

#### 3. पलटवार करने के लिए (Friendly Counter-Taunt)
* *"और तुम आज इतनी जल्दी कैसे आ गए? तुम्हें भी कोई भूत दिखा था क्या?"*
* *"अरे, आज ट्रैफिक नहीं मिला वरना सूरज को उगने में अभी और टाइम लगता।"*

**सलाह:** इस पर बुरा मानने की बिल्कुल जरूरत नहीं है। दोस्तों के बीच ऐसी टांग-खिंचाई आम बात है। हँसते हुए कोई मज़ाकिया जवाब देंगे, तो बात वहीं खत्म हो जाएगी और माहौल खुशनुमा रहेगा।'),
  (N'HI_050', N'एक ग्राहक ने लिखा: ‘तीसरी बार मेरा ऑर्डर देर से आया है, आप लोग बिल्कुल बेकार हैं! मेरे पैसे वापस करो!’ इसका एक विनम्र, संयत और बचाव-रहित जवाब हिंदी में तैयार कीजिए।', N'नमस्कार,

आपका ऑर्डर तीसरी बार देर से पहुँचा, इसके लिए हम ईमानदारी से क्षमा चाहते हैं। यह हमारी ज़िम्मेदारी थी और आपकी नाराज़गी पूरी तरह जायज़ है।

आपने रिफ़ंड माँगा है, तो हम इसे प्राथमिकता पर प्रोसेस कर रहे हैं। कृपया हमें अपना ऑर्डर नंबर बता दें, ताकि हम तुरंत आगे बढ़ सकें। रिफ़ंड की राशि 5 से 7 कार्य-दिवसों में आपके मूल भुगतान माध्यम में लौटा दी जाएगी।

आपने हम पर जो भरोसा किया, उस पर हम खरे नहीं उतरे। हम इस बार-बार की देरी का कारण जाँचेंगे ताकि आगे ऐसा न हो।

धन्यवाद,
[आपका नाम]
[कंपनी का नाम] ग्राहक सहायता');

BEGIN TRANSACTION;

UPDATE dp SET dp.PromptText = t.ptxt
FROM dbo.DimPrompt AS dp JOIN #t AS t ON t.prompt_id = dp.PromptID;
DECLARE @dim INT = @@ROWCOUNT;

UPDATE fe SET fe.ModelResponse = t.resp
FROM dbo.FactEvaluation AS fe JOIN dbo.DimPrompt AS dp ON dp.PromptKey = fe.PromptKey JOIN #t AS t ON t.prompt_id = dp.PromptID;
DECLARE @fact INT = @@ROWCOUNT;

UPDATE x SET x.prompt_text = t.ptxt, x.model_response = t.resp
FROM dbo.master_llm_eval_data_scored AS x JOIN #t AS t ON t.prompt_id = x.prompt_id;
DECLARE @flat INT = @@ROWCOUNT;

IF @dim <> 100 OR @fact <> 100 OR @flat <> 100
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'ROLLED BACK: expected 100 rows each. DimPrompt ' + CAST(@dim AS VARCHAR(10)) + ', FactEvaluation ' + CAST(@fact AS VARCHAR(10)) + ', flat ' + CAST(@flat AS VARCHAR(10));
END
ELSE
BEGIN
    COMMIT TRANSACTION;
    PRINT 'DONE: text updated in DimPrompt, FactEvaluation and master_llm_eval_data_scored';
END
DROP TABLE #t;
GO

-- Check: HI_001 and HI_002 must each start with an answer to their own prompt
SELECT dp.PromptID, LEFT(dp.PromptText, 40) AS prompt_start, LEFT(fe.ModelResponse, 40) AS response_start
FROM dbo.FactEvaluation AS fe JOIN dbo.DimPrompt AS dp ON dp.PromptKey = fe.PromptKey WHERE dp.PromptID IN (N'HI_001', N'HI_002');
GO
