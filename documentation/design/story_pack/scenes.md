# Escape from Taiwan: the scenes of acts 1 and 2, the ten side stories, the talks at home

*26 December 2026. For the chat that builds the game. The words are in `lines.csv`; this file says where, when and in what order they are played. Every line id here is in `lines.csv`, or is marked (kept) and is in `voice_lines_now.csv`.*

**How to read it**

- *pause 1.5 s* is a step of the sequence, between the line above and the line below.
- **(kept)** lines are not touched. They are shown only where something new goes next to them.
- *(notes in brackets)* say how a line is meant, or when it is played. They are not spoken.
- **Sets** names the flags. A flag is set when the step is finished, not when it begins.
- The choices use the DialogueBox. Escape only puts them off, as with Commander Ko's offer.
- The text on notes, cards and screens is in *italics* after "On screen".
- One line is replaced: `a1_tower.02`. No other present line changes.
- Order in this file: Part B (acts 1 and 2), Part A (side stories), Part C (talks and radio), Part D (small local things), Part E (six easy quests, five Easter eggs), then the lists.

## The order in which it is played

| When | What |
|---|---|
| Act 1, the first night | a1_look, a1_rules |
| Act 1, the first day | side_umbrella (1), side_receipt (1), a1_cup, a1_oil, a1_sleeve |
| Act 1, the tower | side_snack (1), a1_lu |
| Act 2, from the first visit home | a1_stool, then **side_lu**, side_screens |
| Act 2, the studio | a2_victor_call, then **side_cat** |
| Act 2, the market | a2_maya_bite, a2_bea, side_milktea; side_tofu |
| Act 2, the hospital | a2_power, a2_arm, a2_lift; at home a2_jun and a2_bowl, or a2_kitchen; side_parcel, side_pineapple, side_roach |
| Act 2, the lab | a2_truck (if he takes it), a2_doses; then side_envelope |
| Act 2, the end | a2_lin_flat, a2_lin_leaves or a2_lin_list; a2_kao |
| Act 3, after the temple | **side_order**, **side_class**; side_dice; radio_typhoon |
| Act 3, Zhonghe | **side_song** |
| Act 3, Tamsui | **side_agei**, then **side_tickets** |
| Act 3, Keelung | **side_ferry**, **side_table** |
| Act 4, before the last night | side_vote; in Songshan **side_rice**, side_umbrella (3) |
| Whenever its conditions are met | the talks at home, Lulu's segments, side_welcome, side_mrt, side_greenman, side_pop, side_claw, side_noodles |

## Pacing

So that the side stories do not crowd the main one:

1. **One at a time is offered.** A new side story does not start within 20 minutes of play of the last one that started. If two are ready, the one that is higher in the table above goes first; the other waits. Finding something by oneself (the envelope, the bride, the shop on Old Street) counts as a start, too.
2. **Nothing starts while the hospital's clock is running** (from `a2_power_heard` to `a2_hospital_out`), nor during a raid, inside the lab, or once `a4_last_night_started` is set. A side story that is open already stays in the journal, and waits.
3. **Two have an end date.** side_lu: before act 2 ends, if Uncle Kao is to come along that night. The journal says so. If it is still open when `a2_lin_call` is set, it goes to the top of the journal. side_vote: before the last night begins.
4. **The small things** (Part D, and the Easter eggs) are not in the journal and do not count. Not more than one of them speaks within five minutes.
5. **After something sad, nothing funny for a while:** no comic scene or talk (side_roach, side_vote, side_dice, home_hui_kao_quake, home_hui_kao_sugar, home_jun_kao_snack, home_hui_jun_married) for one game day after `a2_jun_gone`, `a2_lin_given` or the end of side_order.


# PART B. Acts 1 and 2: what is changed and what is new

Everything not named here is KEPT, word for word, in its present order.

## Act 1

### `a1_look` · The Last Shift: Ting looks back

- **Where:** the FamiWay, the prologue. **Who:** Zhen, Ting, Mr. Wu.
- **Starts:** inside `a1_prologue`, straight after the bite. The present lines stay as they are; two new ones go between them.
- **Play:**
- `a1_prologue.24` (kept) **Zhen:** 啊！ 靠！ It bit me!

1. Ting has stopped in the back door, one hand on the frame. The light of the back room is behind her. She looks at his arm, not at his face.

- `a1_look.01` **Ting:** Zhen? Your arm.  *(Not loud. She has understood it before he has.)*
- *pause 0.6 s*
- `a1_look.02` **Mr. Wu:** Don't look back, kid. Go!  *(Pulling her out by the sleeve.)*

2. The back door swings shut. Then the fight goes on as now.

- `a1_prologue.25` (kept) **Zhen:** Stay down. Stay down!
- `a1_prologue.26` (kept) **Zhen:** Okay. Okay. It's just a scratch. It's just a scratch.
- **Sets:** `a1_ting_saw`.
- **Why:** it is what she means in `a3_ting.02`, "I saw your arm when the shutter came down."

### `a1_rules` · The Fever: Dr. Lin's rules

- **Where:** Zhen's flat, 07:30. **Who:** Zhen, Dr. Lin.
- **Starts:** straight after `a1_fever.21`, in the same scene, before `a1_fever_done` is set.
- **Play:**

1. Dr. Lin has taken a cup from the shelf. She winds a strip of white tape round it while she talks, and puts it down in front of him.

- *pause 1.0 s*
- `a1_rules.01` **Dr. Lin:** Three rules. Your own cup. Your own towel. And nobody touches your blood. Not with one finger.
- `a1_rules.02` **Zhen:** And what do I tell people?
- `a1_rules.03` **Dr. Lin:** Nothing, if you want to be here tomorrow. Frightened people don't ask twice.
- *pause 0.8 s*
- `a1_rules.04` **Dr. Lin:** Promise me, Zhen.
- `a1_rules.05` **Zhen:** My cup, my towel, my blood. I promise.
- **Sets:** `a1_rules_heard`. **Prop from now on:** the cup with the white tape, on the kitchen shelf, until `a2_bowl_given`.

### `a1_cup` · A small moment: the cup

- **Where:** the flat's kitchen. **Who:** Zhen, Ah-Hui.
- **Starts:** `a1_hui_home` is set and Zhen comes within 4 m of Ah-Hui, at least two minutes later. Once.
- **Play:**

1. She is washing up. She holds the cup against the light.

- `a1_cup.01` **Ah-Hui:** Why does this cup have tape on it?
- `a1_cup.02` **Zhen:** It's cracked.
- `a1_cup.03` **Ah-Hui:** Then throw it away!
- *pause 0.6 s*
- `a1_cup.04` **Zhen:** I like it.
- `a1_cup.05` **Ah-Hui:** He likes it. A cracked cup. Sit down. Eat.  *(She puts it back on the shelf, exactly where it was.)*
- **Sets:** `a1_cup_seen`.

### `a1_oil` · A small moment: the green oil

- **Where:** the flat. **Who:** Zhen, Ah-Hui, Uncle Kao (he has come up for his tea).
- **Starts:** `a1_kao_pills_done` and `a1_rage_done`; Zhen comes into the flat. Once.
- **Play:**

1. Ah-Hui has a very small green bottle in her hand. She has already taken the top off.

- `a1_oil.01` **Ah-Hui:** You're holding that arm funny. Come here. I've got the green oil.
- `a1_oil.02` **Zhen:** It's fine, Auntie. I slept on it.
- `a1_oil.03` **Ah-Hui:** Green oil is for everything. Headache, mosquito, broken heart. Give me the arm.

2. She has hold of his cuff. He looks round the room for help, and finds some.

- *pause 0.8 s*
- `a1_oil.04` **Zhen:** Uncle Kao's knees are much worse.
- `a1_oil.05` **Ah-Hui:** Kao! Sit down! Trousers up!
- `a1_oil.06` **Uncle Kao:** What did I do?
- **Sets:** `a1_oil_seen`.

### `a1_sleeve` · A small moment: the sleeves

- **Where:** the lobby. **Who:** Zhen, Uncle Kao.
- **Starts:** `a1_rage_done`, by day, Zhen passes within 5 m of him. Once.
- **Play:**
- `a1_sleeve.01` **Uncle Kao:** Long sleeves, Su. It's twenty-eight degrees.
- `a1_sleeve.02` **Zhen:** I feel the cold.
- *pause 1.2 s*
- `a1_sleeve.03` **Uncle Kao:** Hm. At your age I slept in a river.  *(He looks at the sleeve a little longer than he needs to.)*
- **Sets:** `a1_sleeve_seen`.

### `a1_lu` · The tower: the note has a name on it

- **Where:** the security desk in Taipei 101's lobby. **Who:** Zhen.
- **Starts:** `t101_note_read`, during `a1_tower`. The present line .02 is **replaced**; .03 is kept; one new line follows.
- **The note, on screen:** *Old Kao. If it's you who finds this: the radio is on 89, the generator is in B2. Don't stand about in the lobby, you make it look untidy. I'm still on duty. Lu.*
- **Play:**
- `a1_tower.02` **Zhen:** A note. Old Kao, the radio is on eighty-nine, the generator is in B2. Signed, Old Lu.  *(REPLACES the present a1_tower.02: the note is now written to Uncle Kao by name.)*
- `a1_tower.03` (kept) **Zhen:** Old Lu. Uncle Kao's friend. He made it this far.
- *pause 0.6 s*
- `a1_lu.01` **Zhen:** He wrote, I'm still on duty. On duty where?
- **Sets:** `a1_lu_note`. It opens the side story **Old Lu's Post** (side_lu).

### `a1_stool` · After the Raid: somebody passed

- **Where:** the lobby of Zhen's building. **Who:** Zhen, Uncle Kao.
- **Starts:** `a1_done`, and Zhen comes within 5 m of Uncle Kao for the first time since. The raid itself is unchanged: `a1_raid.07` to `.09` are kept, and he still stays to hold the stairs.
- **What one sees:** he sits on an upturned crate. The red stool is in two pieces beside him, put together so that it almost looks whole. A new scrape on the wall, at the height of a shoulder. He faces the door.
- **Play:**
- `a1_stool.01` **Zhen:** Uncle. Your stool.
- *pause 1.8 s*
- `a1_stool.02` **Uncle Kao:** Somebody passed.  *(Flat. He does not turn round.)*
- `a1_stool.03` **Zhen:** Are you hurt?
- *pause 0.8 s*
- `a1_stool.04` **Uncle Kao:** I said what I said. Is there tea?
- `a1_stool.05` **Zhen:** I'll bring you some. Then we're even.  *(What he said to Zhen on the first morning (a1_morning.09).)*
- **Sets:** `a1_stool_seen`. Until then his other lines and barks are silent. From here on `bark_companions.kao_danger` ("Nobody passes!") is not used again before `side_lu_done`.
- **If the player likes:** any red plastic stool in the city can be carried to him (prompt: *Put it down beside him*).
- `a1_stool.06` **Uncle Kao:** That's not my stool.  *(Only if a stool is brought.)*
- *pause 1.0 s*
- `a1_stool.07` **Uncle Kao:** Leave it there. I'll watch it for you.  *(Only if a stool is brought.)*
- **Sets (only then):** `a1_stool_new`. He is sitting on it the next time one comes by.

## Act 2

### `a2_victor_call` · Victor's first call

- **Where:** Lulu's studio. **Who:** Zhen, Lulu, Dr. Lin; Victor on the emergency band.
- **Starts:** straight after `a2_studio.09`, as Zhen turns to go; the red lamp on the desk comes on. Before `a2_studio_done` is set.
- **Play:**
- `a2_victor_call.01` **DJ Lulu:** Zhen, wait. There's a man on the emergency band. He knows your name, and he said please. I don't like either.
- *pause 0.8 s*
- `phone_victor.01` (kept) **Victor Tsai:** Mr. Su. You don't know me, but you have something that belongs to my company.
- `a2_victor_call.02` **Zhen:** Which company?
- `phone_victor.02` (kept) **Victor Tsai:** Doctor Lin is a brilliant woman, and a sick one. Whatever she told you, she believes it. That's the tragedy.

1. The lamp goes out. Nobody has touched it.

- *pause 1.0 s*
- `a2_victor_call.03` **Dr. Lin:** That was Victor. When he's kind to you, count your fingers.
- `a2_victor_call.04` **Zhen:** How does he know my name?
- `a2_victor_call.05` **DJ Lulu:** You said it on my show, honey. From the eighty-ninth floor.  *(Sorry about it.)*
- **Sets:** `a2_victor_called`. The lines phone_victor.01 and .02 are recorded already and have never been played.

### `a2_maya_bite` · Under the Tarps: the bandage

- **Where:** the camp's clinic, the morning after the raid. **Who:** Zhen, Maya.
- **Starts:** `a2_raid_won`, when Zhen comes to Maya, **before** `a2_market.07`.
- **Play:**

1. The bandage has come loose in the fight. She points at the stool in front of her.

- `a2_maya_bite.01` **Maya:** Sit. Who tied this?
- `a2_maya_bite.02` **Zhen:** I did. With one hand.
- `a2_maya_bite.03` **Maya:** I can see that.

2. She unwinds it. She looks at what is under it. Her hands stop, and then go on. Nobody says anything.

- *pause 3.5 s*
- `a2_maya_bite.04` **Maya:** Keep it dry. Change it every morning. Long sleeves suit you.
- *pause 1.0 s*
- `a2_maya_bite.05` **Zhen:** Thank you.
- `a2_maya_bite.06` **Maya:** For what? I tied a bandage.
- **Sets:** `a2_maya_knows`. Then `a2_market.07` and `.08`, as now, and then a2_bea.

### `a2_bea` · Under the Tarps: the sum

- **Where, who:** the same. **Starts:** straight after `a2_market.08`, before `a2_maya_joined` is set.
- **Play:**
- `a2_bea.01` **Zhen:** What's her name?
- `a2_bea.02` **Maya:** Bea. With every message she sends me a sum. To see if I'm still awake.
- `a2_bea.03` **Zhen:** What's the last one?
- `a2_bea.04` **Maya:** Forty people, and a boat that holds twelve. How many trips?
- *pause 0.8 s*
- `a2_bea.05` **Zhen:** Four.
- `a2_bea.06` **Maya:** I know it's four. I can't send it.
- **Sets:** `a2_bea_known`. It is answered on the radio (radio_bea). **Prop:** a photograph and a strip of paper with the sum on it, by Maya's bed in the flat.

### `a2_power` · Where It Began: the clock on the wall

- **Where:** the flat; then wherever Zhen is. **Who:** Lulu on the radio, Ah-Hui.
- **Starts:** when `a2_hospital` begins (`a2_market_done`), instead of the present hint. If it is not between 22:00 and 03:00, it is an emergency broadcast: the radio in the flat, or his phone.
- **Play:**
- `a2_power.01` **DJ Lulu:** Listen, everybody. The generator at Xinyi General runs dry tonight. The doors in there have electric locks. When the power goes, they open.
- `a2_power.02` **DJ Lulu:** If you've got somebody inside, you have ten hours. Not eleven, honey. Ten.
- `a2_power.03` **Ah-Hui:** That's Jun's hospital. I'm going. Come or don't come.  *(She has her coat on already.)*
- **On screen from now on,** under the objective: *The hospital's power: 10 h 00 m*, counting down in game hours (JUN_HOURS less `a2_hosp_hours`). The journal says: *When the power fails, the locks open. Sleeping costs the hours you sleep.*
- **Reminders,** each once, as the time passes:
- `a2_power.04` **DJ Lulu:** Xinyi General. Five hours.  *(At five hours left.)*
- `a2_power.05` **DJ Lulu:** One hour, honey. If you're going, run.  *(At one hour left.)*
- **If it reaches nought before Zhen is in radiology,** the hospital's windows go dark, and:
- `a2_power.06` **DJ Lulu:** Those were the lights at Xinyi General. I'm sorry.  *(At nought, if a2_jun_found is not set.)*
- **Sets:** `a2_power_heard`; at nought `a2_power_out`. The rest is as now: under ten hours Jun is alive (`a2_jun_alive`), later he is not (`a2_jun_gone`).

### `a2_lift` · In the hospital's lift

- **Where:** the panel beside the lift or the floor sign on the stairs, 1F. **Who:** Zhen. **Starts:** he looks at it, during `a2_hospital`, after `a2_jun_found`. Once. Not if `a2_jun_gone`: then nobody says anything.
- **Play:**
- `a2_lift.01` **Zhen:** One, two, three, five. They left out four. Bad luck, in a hospital.
- **Sets:** `a2_lift_seen`.

### `a2_arm` · Where It Began: Ah-Hui sees the bite

- **Where:** radiology. **Who:** Zhen, Ah-Hui; Jun, if he is alive.
- **Starts:** Jun alive: straight after `a2_hospital.06`. Jun dead: straight after `a2_hospital.08`.
- **Play, if Jun is alive** (`a2_jun_alive`):

1. Zhen holds the door open for them with his bitten arm. The sleeve has slid up, and the bandage has slipped. One sees what is under it.

- `a2_arm.01` **Jun:** Ma, wait. His arm. Look at his arm.
- **Play, if Jun is dead** (`a2_jun_gone`):

2. He holds out the badge. She takes it, and does not let go of his hand. The sleeve has slid up, and the bandage has slipped. She looks for a long time.

- *pause 3.0 s*
- **Both:**
- `a2_arm.02` **Ah-Hui:** What is that? Zhen. What is that?
- `a2_arm.03` **Zhen:** The first night. At the store.
- `a2_arm.04` **Ah-Hui:** You let me cook for you all week, and you said nothing?
- `a2_arm.05` **Zhen:** I kept my own cup.
- *pause 1.0 s*
- `a2_arm.06` **Ah-Hui:** The cup with the tape.
- `a2_arm.07` **Zhen:** I take something for it. Doctor Lin gives it to me. It holds.
- *pause 2.0 s*
- **Then, if Jun is alive:**
- `a2_arm.08` **Ah-Hui:** He stays, Jun. I'm angry with him, and he stays.  *(To Jun, who has stepped back.)*
- **Then, if Jun is dead:**
- `a2_arm.09` **Ah-Hui:** I came here for one boy. I'm not going home with none.  *(Very quiet. She does up his cuff.)*
- **Sets:** `a2_hui_knows`. Then the hint about the trial ward on 8F, as now.

### `a2_jun` · At home: whose shift it was

- **Where:** the flat, the first evening after the hospital. **Who:** Zhen, Jun.
- **Starts:** `a2_hospital_done` and `a2_jun_alive`; Zhen comes within 4 m of Jun.
- **Play:**
- `a2_jun.01` **Jun:** The porter, that night. A-Cai. The eighth floor wanted somebody to move a patient, and it was my turn.
- `a2_jun.02` **Jun:** I was eating. He said, finish your noodles, I'll go.
- *pause 1.0 s*
- `a2_jun.03` **Zhen:** He got as far as my shop.
- `a2_jun.04` **Jun:** Did he say anything?
- `a2_jun.05` **Zhen:** He told us to lock the doors.
- *pause 1.4 s*
- `a2_jun.06` **Jun:** They all had a blue band on, up there. The trial patients. I thought it was for the meals.
- **Sets:** `a2_jun_told`. The porter has a name from here on, and the blue band has been mentioned for the first time.

### `a2_bowl` · At home: the red thread, if Jun is alive

- **Where:** the kitchen. **Who:** Zhen, Ah-Hui. **Starts:** `a2_jun_told`; the next time Zhen is within 3 m of the table.
- **Play:**

1. Rice is on the table. One bowl has a red thread round its foot. The cup with the tape is in the bin.

- `a2_bowl.01` **Ah-Hui:** This bowl's yours. Red thread, so nobody takes it by mistake. The cup is in the bin.
- `a2_bowl.02` **Zhen:** I liked that cup.
- `a2_bowl.03` **Ah-Hui:** Nobody liked that cup. Eat.
- **Sets:** `a2_bowl_given`. **Prop from now on:** the bowl with the red thread on the shelf, apart from the others.

### `a2_kitchen` · At home: the day without a kitchen, if Jun is dead

- **Where:** the flat. **Who:** Maya, Ah-Hui, Uncle Kao, Zhen.
- **Starts:** `a2_hospital_done` and `a2_jun_gone`; Zhen comes home.
- **Day one.** The stove is cold. The kitchen's curtain is drawn. The badge hangs on the nail where her apron was. The cook's role does nothing for 24 game hours.
- `a2_kitchen.01` **Maya:** She's shut the kitchen. Nobody says a word about it today. There are crackers.
- **Sets:** `a2_kitchen_shut`.
- **Day two** (24 game hours later, or after a sleep), when Zhen is in the flat. Everybody is at the table; Uncle Kao has come up. There is one bowl more than there are people. At the empty place lies the badge.
- `a2_kitchen.02` **Ah-Hui:** Sit. All of you. It's getting cold.
- `a2_kitchen.03` **Uncle Kao:** There's one bowl too many.
- *pause 1.0 s*
- `a2_kitchen.04` **Ah-Hui:** No, there isn't.
- *pause 2.5 s*
- `a2_kitchen.05` **Ah-Hui:** And this one's yours, Zhen. With the red thread. Eat.
- **Sets:** `a2_kitchen_open`, `a2_bowl_given`. **Prop from now on:** Jun's place, laid at every meal; the bowl with the red thread.

### `a2_truck` · The Last Truck: evening collection

- **Where:** Xinyi Road, from Lane A to the lab's main gate on Songren Road. **Who:** Zhen; Ah-Hui at the kerb; Lulu on the radio; Commander Ko on the loudhailer.
- **Starts:** `a2_lab_lead`. The yellow garbage truck stands at the kerb where Lane A meets Xinyi Road. When Zhen comes within 12 m:
- `a2_truck.01` **Zhen:** The garbage truck. He did his round every evening, until the tank was empty. The keys are still in it.
- **On the seat:** a pair of work gloves, folded, and a card. *On screen:* *Monday, Tuesday, Thursday, Friday, Saturday. Lane A: wait for the old man on the fourth floor of number 6. He's slow.*
- **The choice** is a thing one does, not a box. The journal shows both: *Get into the lab quietly (the breach in the north wall)* **or** *Fill the garbage truck (one can of petrol) and drive it through the main gate.*
- **Quietly:** as now, all of it. **Sets:** `a2_lab_quiet` on entering the compound without the truck.
- **With the truck:**

1. One `fuel_can` in the tank. The key turns: Für Elise, out of tune and extremely loud. **Sets:** `a2_truck_started`.
2. Passing Lane A, **only if Jun is alive** (`a2_jun_alive`): Ah-Hui comes running out in her slippers with two blue bags. The truck slows down by itself.

- `a2_truck.02` **Ah-Hui:** Wait! Wait! I've got two bags!
- `a2_truck.03` **Zhen:** Auntie, this isn't. Fine. Throw them in.
- `a2_truck.04` **Ah-Hui:** And the kitchen waste? Where's the bucket for the kitchen waste?

3. Along Xinyi Road the dead come out of the lanes and the shops, first three, then thirty, and run after the truck. It must be kept slow enough for them to follow (15 to 25 km/h; the tune falters if he is too fast). Nothing can catch it at that speed.

- `a2_truck.05` **Zhen:** Here they come. Everybody always comes.
- `a2_truck.06` **DJ Lulu:** Honey, is that you on Xinyi Road? I've had three calls. They want to know if you take glass.
- `a2_truck.07` **DJ Lulu:** That's the wrong tune, by the way. Where I grew up it's A Maiden's Prayer.

4. In front of the gate the loudhailer clicks on.

- `a2_truck.08` **Commander Ko:** Unidentified vehicle. Stop there. Is that a garbage truck?
- `a2_truck.09` **Zhen:** Evening collection.
- *pause 1.2 s*
- `a2_truck.10` **Commander Ko:** It's Wednesday. There is no collection on Wednesday.
- *pause 1.5 s*

5. The truck goes through the gate and stops across the yard. The tune plays on. Behind it comes everybody.

- `a2_truck.11` **Commander Ko:** All teams to the gate. All teams to the gate!

6. The guards fight the dead in the yard; the building is nearly empty. Zhen goes in through the loading dock. **Sets:** `a2_truck_used`, `a2_lab_in`, `a2_lab_ko_hello` (so that the block with `a2_lab.01` and `a2_lab_ko.01` to `.03`, in which Ko says that he walked, is not played on this road). From there on everything is as now.

- **Afterwards:** the truck stays in the yard, playing, until its battery is flat. Lulu talks about it (radio_truck).

### `a2_doses` · The Last Truck: batch fourteen

- **Where:** the bioreactor's panel in the lab. **Who:** Zhen; Dr. Lin by phone.
- **Starts:** `a2_pb7c_seen`, **before** `a2_lab.06`.
- **The panel, on screen:** *PB-7C. Batch 14. 340 doses. Released.*
- **Play:**
- `a2_doses.01` **Zhen:** Batch fourteen. Three hundred and forty doses. Released. Doctor, it says your cure is finished.
- `a2_doses.02` **Dr. Lin:** That's impossible. There is no cure yet.
- *pause 0.8 s*
- `a2_doses.03` **Zhen:** The racks are empty. So what went out on the trucks?
- *pause 1.6 s*
- `a2_doses.04` **Dr. Lin:** I don't know. I don't know, Zhen.  *(The first time she has said that.)*
- *pause 0.8 s*
- `a2_lab.06` (kept) **Dr. Lin:** PB-7C. The cure. It's real, Zhen. But it needs the bioreactor, my missing work, and your blood. Stabilised blood.
- `a2_lab.07` (kept) **Zhen:** So I'm the cure now.
- `a2_lab.08` (kept) **Dr. Lin:** You're the only person alive who might be.
- **Sets:** `a2_batch14_seen`.

### `a2_lin_flat` · After the choice: protected

- **Where:** the flat, the morning after. **Who:** Ah-Hui, Dr. Lin, Zhen. **Starts:** `a2_lin_protect` and `a2_lin_home`, after `a2_lin_after.protect_2`, once a night has passed or Zhen comes back in.
- **Play:**
- `a2_lin_flat.01` **Ah-Hui:** She eats here, she washes up here. Doctor or not.
- `a2_lin_flat.02` **Dr. Lin:** I can wash up.
- *pause 1.0 s*
- `a2_lin_flat.03` **Ah-Hui:** That's how you wash a test tube. That's a wok. Move over.
- **Sets:** `a2_lin_settled`.

### `a2_lin_leaves` · After the choice: the witness

- **Where:** the studio's stairs. **Who:** Zhen, Dr. Lin. **Starts:** `a2_lin_witness`, straight after `a2_lin_after.witness_2`.
- **Play:**

1. She has one bag. It is mostly paper.

- `a2_lin_leaves.01` **Dr. Lin:** They're sending a car at four. I've packed. It's mostly paper.
- `a2_lin_leaves.02` **Zhen:** Will they believe you?
- `a2_lin_leaves.03` **Dr. Lin:** I didn't believe me. For fourteen months.
- *pause 1.0 s*
- `a2_lin_leaves.04` **Dr. Lin:** Your doses, Zhen. Every few days. Don't be brave about it.
- **Sets:** `a2_lin_sent`. She is not at the studio after this; in act 3 she is in Colonel Ho's infirmary in Keelung.

### `a2_lin_list` · After the choice: given up

- **Where:** the studio, beside the camp bed, or the flat's fridge door if he does not go back there. **Who:** Zhen, alone. **Starts:** `a2_lin_given`, after the dawn card; a sheet of squared paper with a prompt, *A list, in her handwriting*.
- **Play:**
- `a2_lin_list.01` **Zhen:** She left me a list. Every dose, every day, up to New Year. Keep them cold, she says.
- *pause 1.2 s*
- `a2_lin_list.02` **Zhen:** And at the bottom. Don't be angry with yourself, it brings the fever up.
- **Sets:** `a2_lin_list_read`. Ah-Hui's `a2_lin_after.give_up_2` is played at home, as now.

### `a2_kao` · The bridges close: Uncle Kao

- **Where:** the lobby, that night. **Who:** Zhen, Uncle Kao. **Starts:** `a2_bridges_heard`, straight after `a2_bridges.03`, on the way out; before the end card of act 2.
- **Play, if** `side_lu_done`:
- `a2_kao.01` **Zhen:** Uncle. We're crossing the river tonight.
- *pause 1.5 s*
- `a2_bridges.04` (kept) **Uncle Kao:** Thirty years is enough. Somebody has to keep you children alive.
- `a2_kao.02` **Uncle Kao:** Leave the stool on the stairs. Let them think I'm coming back.

1. He puts the stool on the third step, facing the door (the two halves, or the taped one, or the new one, whichever he has by now), and takes his thermos.

- **Sets:** `a2_kao_left`. From here on he can be asked to come along, outside Xinyi too.
- **Play, if not:**
- `a2_kao.03` **Uncle Kao:** My post is here, Su. Cross your river. I'll look after the door, and your letters.
- **Sets:** `a2_kao_stayed`. He stays in the lobby. He can still be talked round later through Old Lu's Post, which then sets `a2_kao_left`.

# PART A. The ten side stories

Each is a mission with the id of its heading. Unless it says otherwise it can be done at any time after it starts, and never blocks the main story. Nobody infected in any of them is a child, and no way of dying is shown.

### `side_lu` · Old Lu's Post

- **Where:** the lobby of Zhen's building; Taipei 101 (lobby, 89F, B2). **Who:** Zhen, Uncle Kao.
- **Starts:** `a1_lu_note` and `a1_stool_seen`; Zhen comes to Uncle Kao. **Must be done before act 2 ends** if he is to cross the river that night (the journal says so: *Before we cross the river*).
- **Journal:** *Uncle Kao's friend Lu is on duty somewhere in Taipei 101. Kao wants his two hundred dollars back.*

1. **Uncle Kao asks.**

- `side_lu.01` **Uncle Kao:** Su. You were in that tower. Did you see Old Lu?
- `side_lu.02` **Zhen:** Only his note. It had your name on it.
- `side_lu.03` **Uncle Kao:** He owes me two hundred dollars, from the Mid-Autumn barbecue. Go and ask him for it.  *(He is not asking about the money.)*
- **Sets:** `side_lu_asked`.

2. **Follow his rounds.** On walls all over Taiwan hangs a small metal box with a card in it, which the guard signs to show that he came by. Three of them, in any order until the last: the lobby, 89F, B2. Prompt: *The patrol box*. The cards, on screen: *Day 2. Lobby. 12 behind the stairs door. Locked. Lu.* · *Day 3. 89F. Locked. Lu.* · *Day 4. B2. Locked. From the inside. Lu.*

- `side_lu.04` **Zhen:** A patrol box. He signed it. The world ended, and he still signed it.  *(At the first box he opens, whichever it is.)*
- `side_lu.05` **Zhen:** B2. Locked, from the inside. Signed.  *(At B2, the last.)*
- **Sets:** `side_lu_box_1`, `side_lu_box_2`, `side_lu_box_3`.

3. **The guards' room in B2,** a few steps from the generator: a steel door, a window with wire in it, a hatch for keys. Inside, a desk lamp, and a man in uniform with his back to the glass, sitting very straight. He does not turn round. The door cannot be opened, and nothing asks the player to try.

- `side_lu.06` **Zhen:** Mr. Lu? Uncle Kao sent me. It's about two hundred dollars.
- *pause 3.0 s*

4. **The hatch.** Take the logbook, his cap and an envelope: *For Kao, when he stops showing off.*

- `side_lu.07` **Zhen:** Thirty years of this book. Nothing to report. Nothing to report. And then four days of everything.
- **On screen, the last page:** *All floors locked. One guard inside. Handover: nobody to hand over to.* **In the envelope:** two hundred dollars, and an old army paper. *BRIDGE POST: WITHDRAW AT ONCE. Received 21:40, first night.* Under it, in newer ink: *You were so proud, Kao. By the second day I couldn't tell you.*
- **Sets:** `side_lu_found`.

5. **Back to Uncle Kao.**

- `side_lu.08` **Zhen:** He stayed at his desk, Uncle. He locked every door in that building. His own was the last.
- `side_lu.09` **Uncle Kao:** From which side?
- `side_lu.10` **Zhen:** From the inside.
- *pause 2.0 s*
- **The choice** (DialogueBox; speaker Uncle Kao, text: *From which side?*):
  - *Give him the envelope: the order from the bridge.* → `side_lu_order`
  - *Give him the cap. Keep the paper to yourself.* → `side_lu_cap`
- He gets the two hundred dollars either way. He counts them.
- **If the order:**
- *pause 1.5 s*
- `side_lu.11` **Uncle Kao:** This is the order to come home. This is the first night.
- `side_lu.12` **Uncle Kao:** Fifty years I tell that story. He never laughed. I thought he was jealous.
- *pause 1.2 s*
- `side_lu.13` **Uncle Kao:** Three days, on a bridge nobody wanted. And that old devil had the paper in his pocket, and he stayed.
- *pause 1.5 s*
- `side_lu.14` **Uncle Kao:** So. I'm relieved.  *(As a soldier says it.)*
- **If the cap:**
- `side_lu.15` **Uncle Kao:** He was a terrible guard. He could sleep standing up.
- *pause 1.0 s*
- `side_lu.16` **Uncle Kao:** Nobody passed?
- `side_lu.17` **Zhen:** Nobody passed.
- `side_lu.18` **Uncle Kao:** Good. Then one of us held.
- **Sets:** `side_lu_done`; if act 2 is already over, also `a2_kao_left`.
- **Afterwards:** the cap hangs on the hook by the letter boxes, and he straightens it when he goes by. With the order, the paper is pinned under it, and his story about the bridge changes: this line takes the place of `bark_companions.kao_story`.
- `side_lu.19` **Uncle Kao:** Did I ever tell you about the bridge? One night. The rest was stubborn.  *(Only with side_lu_order.)*
- And Uncle Kao can leave his building (a2_kao).

### `side_cat` · Fed Until Friday

- **Where:** 3F of Zhen's building; Lulu's studio. **Who:** Zhen, Ah-Hui, Uncle Kao, Lulu, a very fat cat.
- **Starts:** `a2_studio_done` and `a1_stool_seen`; Zhen comes to Ah-Hui in the flat. Not on the day the kitchen is shut (`a2_kitchen_shut` without `a2_kitchen_open`).
- **Journal:** *Mrs. Chou on the third floor left a cat behind. It sings at night, and the dead have started to listen.*

1. **Ah-Hui has not slept.**

- `side_cat.01` **Ah-Hui:** That cat on the third floor sang all night. Two of those things were on our stairs, listening. Go and see if it's starving.
- **Sets:** `side_cat_asked`.

2. **Mrs. Chou's door,** with the note that is there now. It is not locked.

- `side_cat.02` **Zhen:** Mrs. Chou. The cat is fed until Friday. It isn't Friday any more.

3. **The cat** sits in the middle of the table like a landlord. On its collar: *General*. Prompt: *Look at the bowl.*

- `side_cat.03` **Zhen:** You're not starving. You're enormous.

4. **Somebody has been here:** fresh rice, fresh fish, the bowl washed. Prompt: *Sit down in the dark and wait.* A fade to 22:30. Steps on the stairs, one at a time, with a rest on every landing. The door opens. Uncle Kao, with a saucer.

- **Sets:** `side_cat_waited`.
- `side_cat.04` **Uncle Kao:** Halt! Who goes there? Oh. It's you.
- `side_cat.05` **Zhen:** I'm waiting to see who feeds the cat.
- `side_cat.06` **Uncle Kao:** What cat?

5. The General walks across the table, down a chair, and leans on his leg with its whole weight.

- *pause 2.5 s*
- `side_cat.07` **Zhen:** Three floors, Uncle. With your knees.
- `side_cat.08` **Uncle Kao:** Mrs. Chou asked me to watch the building. There's a cat in the building.
- `side_cat.09` **Zhen:** It's singing them up the stairs. It can't stay here.
- *pause 1.0 s*
- `side_cat.10` **Uncle Kao:** Your radio woman has a door that locks. Take him there. And don't say it was me.

6. **The choice: what Zhen writes on Mrs. Chou's door** (a pen on a string; prompt: *Write something under it*):
  - *"Your cat is safe. Listen to Midnight Taipei."* → `side_cat_note_safe`
  - *"Uncle Kao came up three floors every night."* → `side_cat_note_kao`
7. **Carry the General to Lulu's studio.** He is in a shopping basket, both hands are full, and every half minute he has something to say: the noise of a shout. On foot, by night or by day.

- `side_cat.11` **DJ Lulu:** Oh no. No, honey. Mine doesn't like other cats. She doesn't like other anything.

8. The General steps out of the basket, looks round, and lies down on the warm transmitter. There is nobody else to be seen.

- *pause 2.0 s*
- `side_cat.12` **DJ Lulu:** Where is she? Is she under the desk? She has never been under the desk.
- `side_cat.13` **DJ Lulu:** Well, General. You're on in five minutes.
- **Sets:** `side_cat_done`.
- **Afterwards:** the General sleeps on the transmitter; two eyes under the desk. The stairs at home are quiet at night. On the next Midnight Taipei:
- `side_cat.14` **DJ Lulu:** A message for Xinyi South. The General is eating well. He looks at the door at half past ten.  *(A radio segment, after side_cat_done; title "The General".)*
- With `side_cat_note_safe`, Uncle Kao now has a small radio by his chair, at night. When Zhen passes:
- `side_cat.15` **Uncle Kao:** It's for the news.  *(Before anybody has asked. Only with side_cat_note_safe.)*
- With `side_cat_note_kao`, when Zhen passes the next day:
- `side_cat.16` **Uncle Kao:** Somebody wrote on Mrs. Chou's door. I have put it in the report.  *(Only with side_cat_note_kao.)*
  And on the door, in another hand, under Zhen's line: *And Saturdays.*

### `side_order` · Order 2291

- **Where:** Daan, the lanes off Anhe Road; the flat. **Who:** Zhen, Ah-Hui, Auntie Fang (new).
- **Starts:** mission `a3_temple` completed, so that the order really is two weeks old. Zhen finds the rider's scooter in the lanes, or the phone, if he has it already.
- **Journal:** *Order 2291. One congee, no scallions. The customer is still waiting.*

1. **The scooter** leans against a wall with its stand up. The helmet hangs on the mirror. The box on the back is open, clean and empty. No body, no blood. In the phone holder a phone, still charging from the scooter's battery. Prompt: *Listen.*

- `side_order.01` **Auntie Fang:** A-Jie, it's Ma. It says you're two minutes away. It has said that since Thursday.  *(The voice message on the phone. If the present phone has other words, hers may stay and this one comes after them.)*
- `side_order.02` **Zhen:** Order twenty-two ninety-one. One congee, no scallions. Two weeks late.
- **Sets:** `side_order_phone`.

2. **The list on the phone:** fourteen deliveries after the lights went out. Every one says: *Paid: 0.* Three of the addresses are in these lanes. At each door hangs an empty bag, folded, with a note. *On screen:* *Thank you, rider. The baby ate.* · *We are four. It was enough for six.* · *Tell us your name next time.*

- `side_order.03` **Zhen:** Fourteen deliveries after the city went dark. Nobody paid for one of them.  *(At the second of the three doors.)*
- **Sets:** `side_order_doors`, when all three are read.

3. **A congee.** Ah-Hui, at home.

- `side_order.04` **Ah-Hui:** No scallions? What kind of person doesn't want scallions? Hold it straight. Both hands.  *(He gets the item: a hot congee. It stays hot for two game hours; after that she makes another, and says nothing.)*
- **Sets:** `side_order_congee`.

4. **The address:** the fifth floor of a walk-up. A chair stands just inside the door, facing it. Prompt: *Ring the bell.*

- `side_order.05` **Zhen:** Delivery. Order twenty-two ninety-one.
- *pause 1.5 s*
- `side_order.06` **Auntie Fang:** You're late. You're not my son.
- `side_order.07` **Zhen:** No, Auntie.
- *pause 1.0 s*
- `side_order.08` **Auntie Fang:** I can cook, you know. I order it every night. If I order, he has to come by.
- `side_order.09` **Auntie Fang:** No scallions, because he picks them out. He stays ten minutes, and he eats half. That's the order.
- **The choice** (DialogueBox; speaker Auntie Fang, text: *You've got his phone.*):
  - *"He's not coming, Auntie."* → `side_order_told`
  - *"I only found his phone."* → `side_order_phone_only`
- **If told:**
- `side_order.10` **Zhen:** He's not coming, Auntie. I found his scooter. He was on his way here.
- *pause 2.5 s*
- `side_order.11` **Auntie Fang:** I know. The little picture of the scooter stopped moving. I went on ordering.
- `side_order.12` **Zhen:** He took food to fourteen houses first. That's why he was late.
- *pause 1.2 s*
- `side_order.13` **Auntie Fang:** Fourteen. He told me he was saving for a car.
- **If only the phone:**
- `side_order.14` **Zhen:** I only found his phone. It was still on.
- *pause 1.5 s*
- `side_order.15` **Auntie Fang:** Then he'll want it back. I'll keep it charged.  *(She knows. She has decided.)*
- **Both:**
- *pause 1.0 s*
- `side_order.16` **Auntie Fang:** Sit down. It's too much for one. You have ten minutes.  *(He sits on the chair by the door. The bowl is between them.)*
- *pause 2.0 s*
- `side_order.17` **Auntie Fang:** Leave me that list. Those people still have to eat.
- **Sets:** `side_order_done`.
- **Afterwards:** next time in those lanes her window is lit and steaming, and there are full bags on the fourteen doors. When Zhen passes under it, she leans out:
- `side_order.18` **Auntie Fang:** Order twenty-two ninety-two! Mind the stairs!  *(He may take it: a hot congee, once a day.)*
- With `side_order_phone_only`, the phone lies on her windowsill, plugged in. It still says: *2 minutes away.*

### `side_class` · Class 3-2

- **Where:** the Temple Watch; Yonghe High (its gate, one corridor, one classroom, the door of the broadcast room). **Who:** Zhen, Auntie Chin, Master Wang; Mr. Peng and Pei-shan (new); thirty other students who do not speak.
- **Starts:** mission `a3_temple` completed; Zhen passes the kitchen of the Watch.
- **Journal:** *Thirty-one students of Yonghe High were on their way to the Temple Watch. The noodles are still waiting.*

1. **Auntie Chin** has thirty-one bowls standing upside down on a table.

- `side_class.01` **Auntie Chin:** Class three-two of Yonghe High said they were coming. Thirty-one. I cooked for thirty-one. That was a week ago.
- **Sets:** `side_class_asked`.

2. **The school.** The gate is chained from the inside; there is a way over the bicycle shed. The dead stand about the sports field and look up at the loudspeakers. A gong; then a man's voice, unhurried. Stay out of the field while he speaks: as long as he speaks, they do not move.

- `side_class.02` **Mr. Peng:** Good morning, class three-two. Phones away. Number one. Number two. Number three.  *(On the school's loudspeakers. Two seconds after every number.)*
- `side_class.03` **Mr. Peng:** Number seven. Sit up straight, number seven.
- `side_class.04` **Zhen:** Somebody's calling the register.
- **Sets:** `side_class_heard`.

3. **The classroom.** The curtains are drawn. Thirty-one students sit at their desks with their heads on their arms, as at midday nap, on their little pillows. Nobody moves. After every number one of them lifts a hand and puts it down again. On the blackboard: *Days to the exam*, and a number that has been rubbed out and written again many times.

- `side_class.05` **Pei-shan:** Shh. It's the register.  *(Whispered. The class monitor, by the door.)*
- *pause 1.0 s*
- `side_class.06` **Zhen:** Where's your teacher?
- `side_class.07` **Pei-shan:** In the broadcast room. We were at evening study. He came in with a bite on his hand, and said it was only a precaution, and he locked the door.
- `side_class.08` **Pei-shan:** It's a tape. He coughs at number nineteen. Every morning, the same cough.
- *pause 1.2 s*
- `side_class.09` **Pei-shan:** We're not stupid. But if nobody answers, he's talking to an empty room.
- `side_class.10` **Pei-shan:** He said, wait, and be quiet, until somebody comes. Are you somebody?
- `side_class.11` **Zhen:** I work in a shop. But I came.
- **Sets:** `side_class_met`.

4. **The broadcast room.** The door is locked; behind the frosted glass it is dark and still. In the rack beside the door the tape deck runs on the bell's own battery. Next to it lies the case. *On screen:* *Side A: every morning. Side B: when somebody comes.*

- **The choice** (at the tape deck):
  - *Turn the tape over.* → `side_class_tape`
  - *Leave it, and tell them yourself.* → `side_class_zhen`
- **If the tape** (over the loudspeakers, in the classroom):
- `side_class.12` **Mr. Peng:** Class three-two. If you can hear this side, somebody came. Go with them. Take your jackets, it's cold at night.
- `side_class.13` **Mr. Peng:** Number nineteen, your essay was good. I should have said so. That's all. Class dismissed.
- **If Zhen** (at the front of the class):
- `side_class.14` **Zhen:** He did his job. Every one of you, every morning. Now it's time to go. Take your jackets.
- **Both:**
- *pause 2.0 s*
- `side_class.15` **Pei-shan:** Stand up. Bow.  *(The way every lesson ends. Thirty-one chairs. They bow to the loudspeaker.)*
- *pause 2.0 s*
- She goes to the blackboard, rubs out the number, and writes one less. Then she puts the chalk back.

5. **To the temple,** in two rows, holding one long skipping rope. They make no noise at all. The player goes ahead and clears the lanes; if he shoots, they crouch and wait. (Eight figures are enough to see; the rest is footsteps.) If he loses sight of them, they stop where they are.
6. **The gate.** Master Wang has two red wooden blocks in his hand.

- `side_class.16` **Master Wang:** Thirty-one is a lot of rice. I must ask the gods.  *(He throws them. Both land flat side up: the gods are laughing.)*
- *pause 1.5 s*
- He throws again. They are still laughing. He throws a third time: one is up, and one is down.
- *pause 1.5 s*
- `side_class.17` **Master Wang:** There. Yes. You only have to be polite, and go on asking.
- **Sets:** `side_class_done`.
- **Afterwards:** thirty-one jackets on a line in the temple's yard; two rows on the steps in the morning, and somebody calls the numbers. The number on a new blackboard goes on counting down. With `side_class_zhen`, Pei-shan comes to Zhen the next time he is there:
- `side_class.18` **Pei-shan:** There was another side to that tape. You didn't tell us. I'd like to hear it. Not today.  *(Only with side_class_zhen. She is not angry.)*
- The case is in Zhen's pack until then (an item, *A tape, side B*); she takes it. On the radio: radio_class.

### `side_song` · One Last Song

- **Where:** Zhonghe: a lane by the industrial park, two old houses wall to wall, a factory yard with a steel gate. **Who:** Zhen, Mrs. Tseng and Uncle Bao (both new).
- **Starts:** mission `a3_industrial` started; Zhen comes into the lane.
- **Journal:** *Mrs. Tseng is on the third floor. Forty of the dead are under her window. Next door lives a man with a karaoke machine.*

1. **The window.** Forty of the dead stand in the lane and look up. An elderly woman leans out and talks to Zhen on the roof opposite, very quietly.

- `side_song.01` **Mrs. Tseng:** Not so loud! Forty. I counted them. I have had time.
- `side_song.02` **Mrs. Tseng:** They only like noise. The loudest thing in Zhonghe is that idiot next door. And now, of course, he's quiet.
- **Sets:** `side_song_asked`.

2. **Next door,** over the roof. Uncle Bao sits in the dark beside a karaoke machine under a lace cloth. On the wall, in frames, thirty-one letters.

- `side_song.03` **Uncle Bao:** Thirty-one complaints. All from her. I kept every one. She has beautiful handwriting.
- `side_song.04` **Zhen:** I need that machine, Uncle. As loud as it goes.
- `side_song.05` **Uncle Bao:** With the echo?
- `side_song.06` **Zhen:** All the echo you've got.
- *pause 1.0 s*
- `side_song.07` **Uncle Bao:** I don't sing for people. I sing with the door shut. All these years, she's the only one who heard me.
- **Sets:** `side_song_bao`.

3. **Get ready:** one loudspeaker on the wall of the factory yard; a cable to the yard's generator (one can of petrol, `fuel_can`); the steel gate open. The journal ticks them off. **Sets:** `side_song_ready`.

- **The choice** (at the machine):
  - *He sings, from the roof over the yard. You bring her out.* → `side_song_live`
  - *Leave the machine in the yard, playing by itself. It won't come back.* → `side_song_machine`
4. **If he sings:** he stands on the roof in a white shirt, with the microphone in both hands.

- `side_song.08` **Uncle Bao:** Good evening, Zhonghe. This one is for the lady on the third floor.  *(The echo says it three more times.)*
- *pause 1.0 s*
- `side_song.09` **Uncle Bao:** Rain on the window, and rain on the door. Nobody asks me to sing any more.  *(Sung (tools/voice/sing.py), slow, an old ballad's tune; his own words. A little flat on "door".)*
- `side_song.10` **Uncle Bao:** Rain, if you see her, then tell her from me. The lamp is still on, and there's water for tea.  *(Sung. The rest of the song is the same two verses with the accompaniment.)*

5. The forty go up the lane, round the corner and through the gate. Zhen takes Mrs. Tseng down the stairs and past the last of them, at a walk, and then shuts the gate from outside (hold to push). She stops once.

- `side_song.11` **Mrs. Tseng:** He's flat. He's always flat on that word.  *( Zhen has not said anything.)*
- *pause 1.0 s*
- `side_song.12` **Mrs. Tseng:** Be quiet. I'm listening.

6. When the gate is shut, the machine plays its little fanfare. On its display: **100 POINTS**.

- `side_song.13` **Uncle Bao:** A hundred! Did you hear that? A hundred!

7. **If the machine goes alone:** he puts the lace cloth over it himself.

- `side_song.14` **Uncle Bao:** Take it. And leave the echo on. She likes the echo. She'd never say so.

8. The same way with Mrs. Tseng, but the song is somebody else's, and the yard keeps the machine. When the gate is shut:

- `side_song.15` **Mrs. Tseng:** It's going to be very quiet now.  *(Looking at his window, not at the yard.)*
- **Sets:** `side_song_done`.
- **Afterwards:** the lane is empty, a safe way through to the industrial park. The dead in the yard sway to a tune until the petrol is gone. In the evening, from the lane, with `side_song_live`: three knocks on a wall, and
- `side_song.16` **Mrs. Tseng:** Complaint number thirty-two! It was too short!  *(Through her wall. Then he sings. Only with side_song_live.)*
- With `side_song_machine`, Uncle Bao on his step:
- `side_song.17` **Uncle Bao:** She knocked on the wall last night. I thought, here comes a letter. She said, well, go on, then.  *(Only with side_song_machine.)*
  In the evening one hears him sing without a machine.

### `side_agei` · A-gei for One

- **Where:** Tamsui, a small shop on Old Street, two floors. **Who:** Zhen, Mrs. Yeh and Mr. Yeh (both new).
- **Starts:** mission `a3_tamsui` started; Zhen goes past the only lit shop on Old Street.
- **Journal:** *Mrs. Yeh on Old Street still cooks. She sets one bowl, and carries it upstairs to a locked door.*

1. **The shop.** Steam, one lamp, one bowl. She puts it in front of Zhen before he has sat down.

- `side_agei.01` **Mrs. Yeh:** One a-gei left. Sit, sit. You want the sauce? Everybody wants the sauce.
- `side_agei.02` **Zhen:** Aren't you eating, Auntie?
- `side_agei.03` **Mrs. Yeh:** I've eaten already.  *(She has not. Everybody knows this sentence.)*

2. Upstairs: three slow knocks.

- *pause 1.5 s*
- `side_agei.04` **Mrs. Yeh:** That's my husband. Don't go up. He's not himself.
- `side_agei.05` **Mrs. Yeh:** I bring the bowl, and I shut the door quickly. If I'm slow, he gets out.
- **Sets:** `side_agei_met`.

3. She lifts the tray, and has to put it down again. Her hands are shaking. Prompt: *Carry it up for her.* She gives him the key and does not look at him. **Sets:** `side_agei_key`.
4. **The stairs.** Dark. Another three knocks as he reaches the top. The player has a tray in both hands and cannot hold a weapon; he can put it down first, if he likes, and go in with one. The key; the door.
5. A tidy room, a window on the river. An old man in a clean shirt and a tie stands at the window with his hat in his hand. He turns round. He is quite well.

- `side_agei.06` **Mr. Yeh:** There you are. Is the ferry in?
- *pause 1.5 s*
- `side_agei.07` **Zhen:** Mr. Yeh. You're all right.
- `side_agei.08` **Mr. Yeh:** I'm meeting my wife. She sells a-gei on Old Street. She's twenty-four.
- *pause 1.0 s*
- `side_agei.09` **Mr. Yeh:** You've got tall. Did you come on the train?
- **The choice** (DialogueBox; speaker Mr. Yeh, text: *You've got tall. Did you come on the train?*):
  - *"Yes, Dad. It was full."* → `side_agei_son`
  - *"I'm not your son, sir."* → `side_agei_truth`
- **If the son:**
- `side_agei.10` **Zhen:** Yes, Dad. It was full.
- `side_agei.11` **Mr. Yeh:** It's always full on a Sunday. Take this down to your mother. She gives me hers. She thinks I don't know.  *(He holds out the bowl. He has eaten exactly half.)*
- **If the truth:**
- `side_agei.12` **Zhen:** I'm not your son, sir. I work in a shop.
- `side_agei.13` **Mr. Yeh:** That's a good job. Then take this down to my wife. She gives me hers. She thinks I don't know.  *(The same half bowl.)*
- **Sets:** `side_agei_up`.

6. **Downstairs.** He puts the half bowl in front of her.

- *pause 1.0 s*
- `side_agei.14` **Zhen:** He says you give him yours.
- *pause 2.0 s*
- `side_agei.15` **Mrs. Yeh:** He can't remember my name. How can he remember that?
- `side_agei.16` **Mrs. Yeh:** Every evening he goes to meet the ferry. With those things outside. So every evening I lock my husband in.
- **Sets:** `side_agei_told`.

7. **Bring something to cook for three** (three of any food; Captain Chen's fish counts, if he is asked). Give it to her. A fade: the table, three bowls, Mr. Yeh in his tie between them. The door upstairs stands open. A bell hangs on the shop's door now.

- `side_agei.17` **Mrs. Yeh:** Three. Sit down, before it gets cold.
- `side_agei.18` **Mr. Yeh:** This is good. You should marry whoever made this.  *(To Zhen, quite seriously.)*
- **Sets:** `side_agei_done`.
- **Afterwards:** a hot a-gei, once a day, whenever Zhen is in Tamsui. At dusk the two of them stand on the wharf for ten minutes, arm in arm, and look for the ferry. With `side_agei_son`, when he comes in:
- `side_agei.19` **Mrs. Yeh:** He asks for you. Come on a Sunday, if you can.  *(Only with side_agei_son.)*

### `side_tickets` · Two Tickets

- **Where:** the ferry wharf at Tamsui; the far bank is only seen. **Who:** Zhen, Yi-chun and Po-han (both new); Captain Chen.
- **Starts:** mission `a3_tamsui` completed; Zhen goes onto the ferry wharf.
- **Journal:** *A bride is waiting at the wharf for a ferry that does not come. Every night at nine there is a light on the other side.*

1. **The wharf.** A young woman in a wedding dress, a yellow raincoat and rubber boots, on a suitcase, under a lamp.

- `side_tickets.01` **Yi-chun:** Is that the ferry? No. You don't look like a ferry.
- `side_tickets.02` **Zhen:** There hasn't been a ferry for two weeks.
- `side_tickets.03` **Yi-chun:** Then it's late. The banquet's on Saturday. Twenty tables.
- `side_tickets.04` **Yi-chun:** He went over to fetch his mother, and he forgot his ticket. Look. Two. How can he come back without his ticket?
- *pause 1.0 s*
- `side_tickets.05` **Yi-chun:** And there are looters over there. Every night, at nine, a light. So I put my lamp out, and I hide.
- **Sets:** `side_tickets_met`.

2. **Wait until nine** (prompt on the bench: *Wait with her*). She puts out the lamp. Across the water a light: two flashes. Dark. Two flashes.

- *pause 4.0 s*
- `side_tickets.06` **Zhen:** Two flashes. Then he waits. Then two again. Looters don't wait.
- *pause 1.5 s*
- `side_tickets.07` **Yi-chun:** Every night. And every night I put my lamp out.
- **Sets:** `side_tickets_light`.
- **The choice** (on the wharf):
  - *Answer him with fireworks. All Tamsui will see it.* → `side_tickets_fire` (needs the power Beehive Blast; without it the line is grey: *The aunties in Yonghe have fireworks*)
  - *Ask Captain Chen for his small boat.* → `side_tickets_boat`
3. **If fireworks:** she takes off the boots, and puts on her shoes.

- `side_tickets.08` **Yi-chun:** Everything in Tamsui will see it? Good. Then everything in Tamsui is invited.
  Fire the rack over the water. Two waves come along the promenade; hold the end of the wharf for three minutes, with her lamp burning behind him. Out of the dark comes a rowing boat, badly rowed.
4. **If the small boat:** Captain Chen, by the Golden Harvest.

- `side_tickets.09` **Captain Chen:** A wedding? Why didn't you say so? Take the small one. She leaks on the left, so sit on the right.
  Row across in the dark by the light on the far side, without a lamp, and back with one man more. It is quiet, and slow, and the player bails (hold).
5. **The wharf again.** He has a suit on, wet to the knees.

- *pause 1.0 s*
- `side_tickets.10` **Po-han:** You put your lamp out. Every night. I thought you'd changed your mind.
- `side_tickets.11` **Yi-chun:** I thought you were a looter.
- *pause 1.0 s*
- `side_tickets.12` **Yi-chun:** You forgot your ticket.  *(She gives it to him.)*
- `side_tickets.13` **Po-han:** My mother's still over there. She says, not in that boat, and not in her good shoes.
- **Sets:** `side_tickets_met_groom`.

6. **Saturday** (the next evening; prompt on the lamp: *Stay for the wedding*). One round table with a red plastic cloth, on the wharf. Captain Chen is there if `a3_chen_hold_open` is set; if not, his place is laid and empty, because he does not leave his boat alone. If `side_agei_done` is set, Mrs. Yeh has cooked and Mr. Yeh is wearing his tie. Two flashes from the other side now and then: the mother.

- **The red envelope** (prompt: *Put something in the envelope*): *twelve hundred* → `side_tickets_1200` · *fourteen hundred* → `side_tickets_1400`
  With fourteen hundred:
- `side_tickets.14` **Yi-chun:** Fourteen hundred? With a four in it? Are you trying to kill us?  *(Delighted. Only with side_tickets_1400.)*
- `side_tickets.15` **Zhen:** It's all the change I had.  *(Only with side_tickets_1400.)*

7. The bowls are empty. The groom reaches for his wallet; so does she.

- `side_tickets.16` **Po-han:** Put that away! I'm paying!
- `side_tickets.17` **Yi-chun:** Let go! My family's paying!
- `side_tickets.18` **Zhen:** There isn't a bill.
- **Sets:** `side_tickets_done`.
- **Afterwards:** their photograph hangs in the flat. The lamp on the wharf burns every night, and at nine it answers. On the radio: radio_wharf.

### `side_table` · A Table for the Hungry

- **Where:** Keelung, a lane of the night market that runs down to the harbour steps. **Who:** Zhen, Uncle Hsieh (new).
- **Starts:** `a3_fei_met`; after 21:00 Zhen comes into the lane.
- **Journal:** *Uncle Hsieh is laying a table in the street for guests who come at midnight. He needs somebody who can sit still.*
- **The rule of this scene:** nobody says the word "ghosts". They are "the good brothers".

1. **The table.** Red cloth, twelve bowls, oranges, a row of lanterns going down the lane. As Zhen comes near, he whistles two notes of Lulu's song (a sound, not a line).

- `side_table.01` **Uncle Hsieh:** Don't whistle! Not at night! Do you want them to follow you home?
- `side_table.02` **Zhen:** They already do.
- `side_table.03` **Uncle Hsieh:** This should have been in the seventh month. But the good brothers came late this year, so the table is late, too.
- `side_table.04` **Uncle Hsieh:** And it's our family's turn. Fifteen years, we wait for one turn. You think I'd miss it for this?
- **Sets:** `side_table_met`.

2. **Help him:** rice in twelve bowls, chopsticks, light the lanterns down to the steps (seven). At the first bowl Zhen stands the chopsticks up in the rice.

- `side_table.05` **Uncle Hsieh:** Not standing up! Lay them flat! That's for funerals. These are guests.
- `side_table.06` **Uncle Hsieh:** At midnight you sit here. You don't run, you don't hit anybody, and you don't say that word.
- `side_table.07` **Zhen:** What word?
- `side_table.08` **Uncle Hsieh:** The one you were just going to say.
- **Sets:** `side_table_laid`.

3. **Midnight.** He strikes a small gong, once. He sits, and so does Zhen, and the player can only look. The dead come up the lane, twenty of them, slowly, past the table, close enough to touch. Some stop. Those who stop look at the bowls. If the player looks one of them in the face for more than three seconds, it leans closer; if he looks down at his own bowl, it goes on. Nobody is hurt if he sits still; if he gets up, they turn on him, it is a fight, and Uncle Hsieh says that they will try again tomorrow.

- `side_table.09` **Uncle Hsieh:** Let them look. They only want what everybody wants.  *(Whispered, without moving his lips.)*

4. They go on from lantern to lantern, down to the harbour steps, and stand there with their faces to the water. (About ninety seconds in all.)

- *pause 2.0 s*
- **Sets:** `side_table_sat`.
- `side_table.10` **Zhen:** They followed the lanterns. Away from the houses.
- `side_table.11` **Uncle Hsieh:** Every night the table stands one door further down. The neighbours say I'm mad. Let them say it. They sleep.

5. **One bowl is left.**

- `side_table.12` **Uncle Hsieh:** This one's for whoever you like. Somebody who had no funeral.
- **The choice** (DialogueBox; speaker Uncle Hsieh, text: *Somebody who had no funeral.*):
  - *Grandpa.* → `side_table_grandpa`
  - *The porter from the first night.* → `side_table_porter`
  - *A-Ming.* → `side_table_ming` (only if `a3_blue_band`)
- `side_table.13` **Zhen:** My grandpa. He'll say the fish is too salty, and then he'll finish it.  *(side_table_grandpa. He had a funeral; Zhen could not afford a good one.)*
- `side_table.14` **Zhen:** The porter. He told me to lock the doors. I never asked his name.  *(side_table_porter, if a2_jun_told is not set.)*
- `side_table.15` **Zhen:** A-Cai. He took a friend's shift, so that the friend could finish his noodles.  *(side_table_porter, if a2_jun_told is set.)*
- `side_table.16` **Zhen:** A-Ming. He asked the gods about breakfast once. They told him to wait.  *(side_table_ming.)*
- *pause 1.5 s*
- `side_table.17` **Uncle Hsieh:** Then he's waited long enough. Say his name, and sit down. You eat, too. Nobody here asks about a sleeve.  *(He has seen it, and has laid a thirteenth bowl.)*
- **Sets:** `side_table_done`.
- **Afterwards:** the lane is empty of the dead at night. Each time Zhen comes by, the table is one door nearer to the water, and the lanterns fewer. When Uncle Hsieh is greeted:
- `side_table.18` **Uncle Hsieh:** The fish shop tonight. Six more doors, and then it's the sea.  *(After side_table_done.)*

### `side_ferry` · The Ferry

- **Where:** Keelung: the wall by the terminal's door; the night-market lanes, stall 56. **Who:** Zhen, A-Zhu (new), Colonel Ho.
- **Starts:** mission `a3_authority` completed, so that Colonel Ho has told him about the ferry (a3_ho.01); by day Zhen passes the wall.
- **Journal:** *Colonel Ho has put up the list of the two hundred and twelve. Every morning a woman leaves an orange under number 188.*

1. **The wall:** four typed sheets, two hundred and twelve lines. A woman in a good winter coat puts an orange down.

- `side_ferry.01` **Zhen:** Is that your family?
- `side_ferry.02` **A-Zhu:** No. That's me. One hundred and eighty-eight. Chang A-Zhu.
- *pause 1.5 s*
- `side_ferry.03` **A-Zhu:** I sold my ticket. Three thousand dollars, and this coat. I thought, there'll be another one on Saturday.
- `side_ferry.04` **A-Zhu:** She didn't say her name. And I didn't ask her. I was counting the money.
- `side_ferry.05` **Zhen:** What do you remember?
- `side_ferry.06` **A-Zhu:** A plaster on her thumb. She smelled of fried squid. There's something in the pocket. I haven't looked.  *(She has carried it for two weeks.)*
- **Sets:** `side_ferry_met`.

2. She lets Zhen put his hand in the pocket (prompt: *Look in the pocket*): a key with a tag, *56*.
3. **Stall 56** in the night-market lanes. The key opens the shutter. A fryer, clean; an apron, folded; on the wall the licence with a photograph, and a calendar. The day of the ferry has a little boat drawn on it.

- `side_ferry.07` **Zhen:** Stall fifty-six. Kuo Hsiu-feng. Fried squid. She washed the pan before she left.
- **Sets:** `side_ferry_name`.

4. **Back to the wall.**

- `side_ferry.08` **Zhen:** Her name was Kuo Hsiu-feng.
- *pause 1.5 s*
- `side_ferry.09` **A-Zhu:** Hsiu-feng. That's a much better name than mine.
- `side_ferry.10` **A-Zhu:** If I say it, everybody knows what I sold. If I don't, she isn't anybody. What would you do?
- **The choice** (DialogueBox; speaker A-Zhu, text: *What would you do?*):
  - *"Tell him. I'll come with you."* → `side_ferry_told`
  - *"Keep the name. Look after it."* → `side_ferry_kept`
5. **If told:** the desk at the check. Colonel Ho is writing.

- `side_ferry.11` **Zhen:** Colonel. Number one hundred and eighty-eight is standing behind me.
- `side_ferry.12` **A-Zhu:** I sold her my place, sir. Her name is Kuo Hsiu-feng.
- *pause 2.5 s*
- He gets up, goes to the wall himself, and takes the cap off his pen.
- `side_ferry.13` **Colonel Ho:** How do you write Hsiu?  *(What anybody in Taiwan asks about a name. He asks it as if it were the most important question of the day.)*
- **Sets:** `side_ferry_done`. **Afterwards:** line 188 is struck out and written again by hand, and there are two oranges. Stall 56 is open:
- `side_ferry.14` **A-Zhu:** Fried squid! Stall fifty-six! No pushing!  *(Only with side_ferry_told. Hot food, once a day.)*

6. **If kept:**

- `side_ferry.15` **Zhen:** Keep the name. Look after it. She paid for it.
- `side_ferry.16` **A-Zhu:** Then I'll be the two of us. I'll bring two oranges.
- **Sets:** `side_ferry_done`. **Afterwards:** two oranges under 188 every morning. Colonel Ho, if Zhen passes him there:
- `side_ferry.17` **Colonel Ho:** Two oranges, every morning, under one eighty-eight. Nobody can tell me why.  *(Only with side_ferry_kept.)*

### `side_rice` · There's Rice

- **Where:** Songshan: a ground-floor flat in the lane behind the airport's wall; the airfield. **Who:** Zhen, Hao; Grandma Lin and a guest (both new); ten other guests who do not speak.
- **Starts:** `a4_hao_found`; Zhen goes over the wall to the lane with the lit kitchen.
- **Journal:** *Hao went home to eat the rice. Go and see if he got there.*

1. **The door** is not locked. In the hall stand thirteen pairs of shoes in rows, and a stand full of umbrellas.

- `side_rice.01` **Zhen:** The door's unlocked.
- `side_rice.02` **Grandma Lin:** Shoes! Shoes off! I don't care what's out there!

2. **The room.** One round table, eleven people round it, shoulder to shoulder, eating. Grandma Lin comes with a bowl and puts it into his hands.

- `side_rice.03` **Grandma Lin:** Another Hao! Sit. You're too thin.
- `side_rice.04` **Hao:** I'm in the kitchen! There's nowhere to sit!  *(From the kitchen.)*
- `side_rice.05` **Guest:** I heard it on the radio, every night. The door's unlocked, and there's rice. I'm not Hao. I was hungry. She gave me a bowl before I could explain.
- `side_rice.06` **Grandma Lin:** I said to myself, that boy has a lot of friends.
- **Sets:** `side_rice_home`.

3. **The kitchen.** Hao stands at the stove with a wooden spoon. The rice bin is open.

- `side_rice.07` **Hao:** I came home, and a man I'd never seen before asked me if I'd eaten.
- *pause 0.8 s*
- `side_rice.08` **Hao:** Look. One cup left. She's been putting in more water. She thinks nobody has noticed.
- `side_rice.09` **Zhen:** Hao. Forty chicken with rice.
- `side_rice.10` **Hao:** No. No! I said I never want to see another one.
- *pause 1.5 s*
- `side_rice.11` **Hao:** And nine vegetarian.
- **Sets:** `side_rice_empty`.

4. **Back over the wall, with him and a trolley.** The catering truck stands on the grass. Load the boxes (three trips to the trolley), and push it home through the lane; the wheels squeak, and the dead on the field hear it. Hao will not touch the ones with chicken. **Sets:** `side_rice_meals`.
5. **The table.** Everybody has moved up. There is a place for Hao, on a rice bin.

- `side_rice.12` **Grandma Lin:** Nine vegetarian? Good. That's for the first and the fifteenth.
- *pause 1.0 s*
- `side_rice.13` **Hao:** If Lulu says it again tonight, there'll be twenty more tomorrow. What do we tell her?
- **The choice** (DialogueBox; speaker Hao, text: *What do we tell her?*):
  - *"The truth. The door's unlocked, and there's chicken."* → `side_rice_open`
  - *"Tell her Hao's home. Let your grandma sleep."* → `side_rice_closed`
- **If open:**
- `side_rice.14` **Zhen:** The truth. The door's unlocked, and there's chicken.
- **If closed:**
- `side_rice.15` **Zhen:** Tell her Hao's home. Let your grandma sleep.
- `side_rice.16` **Grandma Lin:** And if there's another boy called Hao? Leave the door.  *(She does not lock it. Only with side_rice_closed.)*
- **Sets:** `side_rice_done`.
- **Afterwards:** with `side_rice_open` there are two tables, and one of them is in the lane; with `side_rice_closed` there is one, and Hao sits at it. `radio.02` is not played any more; radio_rice takes its place. And in the umbrella stand is something that Zhen knows (side_umbrella).

# PART C. Talks at home, and Lulu on the radio

**How the talks play:** Zhen is in the flat, nothing else is being said, nobody has spoken for 60 seconds, both people are at home and not hungry. One talk a visit, each once, in the order of this list. They stay where they are and turn to each other. If Zhen leaves the flat, the talk stops and is played again another time. Each sets `heard_` and its id, so that a load does not repeat it.

### `home_hui_kao_sugar` · Tainan

- **Live there:** Ah-Hui, Uncle Kao. **Must have happened:** `a1_rage_done`.
- `home_hui_kao_sugar.01` **Ah-Hui:** Who put sugar in my noodles?
- `home_hui_kao_sugar.02` **Uncle Kao:** He's from Tainan. It's not his fault.
- `home_hui_kao_sugar.03` **Ah-Hui:** There was sugar on the tomatoes. With soy sauce. And ginger!
- `home_hui_kao_sugar.04` **Zhen:** That's how you eat tomatoes.
- `home_hui_kao_sugar.05` **Ah-Hui:** Kao. Hide the sugar.
- **Sets:** `heard_home_hui_kao_sugar`.

### `home_hui_kao_stool` · The tape

- **Live there:** Ah-Hui, Uncle Kao. **Must have happened:** `a1_stool_seen`, not `a2_kao_left`.
- `home_hui_kao_stool.01` **Ah-Hui:** Give me that stool. I've got tape.
- `home_hui_kao_stool.02` **Uncle Kao:** It's not for sitting on any more.
- *pause 0.8 s*
- `home_hui_kao_stool.03` **Ah-Hui:** Everything is for sitting on, if there's enough tape.
- `home_hui_kao_stool.04` **Uncle Kao:** Not the yellow tape.
- `home_hui_kao_stool.05` **Ah-Hui:** It's red. What do you think I am?
- **Sets:** `heard_home_hui_kao_stool`. **Afterwards:** the stool is in one piece, with a great deal of red tape. He does not sit on it.

### `home_hui_maya_eaten` · Have you eaten

- **Live there:** Ah-Hui, Maya. **Must have happened:** `a2_maya_joined`.
- `home_hui_maya_eaten.01` **Ah-Hui:** Have you eaten?
- `home_hui_maya_eaten.02` **Maya:** We say that at home, too. The same words. It doesn't mean food.
- `home_hui_maya_eaten.03` **Ah-Hui:** Of course it means food.
- *pause 1.0 s*
- `home_hui_maya_eaten.04` **Maya:** Yes, Auntie. I've eaten.
- `home_hui_maya_eaten.05` **Ah-Hui:** You haven't. Sit.
- **Sets:** `heard_home_hui_maya_eaten`.

### `home_hui_kao_quake` · The lamp

- **Live there:** Ah-Hui, Uncle Kao. **Must have happened:** `a2_market_done`. **First:** the lamp over the table swings, the cups ring for four seconds. Nobody gets up.
- *pause 4.0 s*
- `home_hui_kao_quake.01` **Uncle Kao:** Four point two.
- `home_hui_kao_quake.02` **Ah-Hui:** Four point five. The lamp went round twice.
- `home_hui_kao_quake.03` **Zhen:** Shouldn't we get under the table?
- `home_hui_kao_quake.04` **Uncle Kao:** For a four point two?
- `home_hui_kao_quake.05` **Ah-Hui:** Hold the soup.
- **Sets:** `heard_home_hui_kao_quake`.

### `home_kao_maya_bowl` · The bowl with the thread

- **Live there:** Uncle Kao, Maya. **Must have happened:** `a2_bowl_given`.
- `home_kao_maya_bowl.01` **Uncle Kao:** Why has the boy got his own bowl?
- `home_kao_maya_bowl.02` **Maya:** He eats a lot.
- *pause 1.2 s*
- `home_kao_maya_bowl.03` **Uncle Kao:** In the army there was one who had his own bowl. Nobody asked. We took turns to wash it.
- `home_kao_maya_bowl.04` **Maya:** And how was he?
- `home_kao_maya_bowl.05` **Uncle Kao:** Hungry. Like everybody.
- **Sets:** `heard_home_kao_maya_bowl`.

### `home_kao_jun_army` · Four months

- **Live there:** Uncle Kao, Jun. **Must have happened:** `a2_jun_told`.
- `home_kao_jun_army.01` **Uncle Kao:** You did your service?
- `home_kao_jun_army.02` **Jun:** Four months, Uncle. I looked after the projector.
- `home_kao_jun_army.03` **Uncle Kao:** Four months! I've had colds that were longer than that.
- *pause 0.8 s*
- `home_kao_jun_army.04` **Jun:** It was a very old projector.
- **Sets:** `heard_home_kao_jun_army`.

### `home_jun_kao_snack` · The green bag

- **Live there:** Jun, Uncle Kao. **Must have happened:** `a2_jun_told`. **First:** the radio in the flat is playing quietly. The green bag of coconut puffs that was on top of it is gone.
- `home_jun_kao_snack.01` **Jun:** Where's the green bag? There was a green bag on the radio.
- `home_jun_kao_snack.02` **Uncle Kao:** The coconut one? I was hungry.
- `home_jun_kao_snack.03` **Jun:** Uncle. That wasn't food. That was maintenance.

1. The radio crackles, and goes out.

- *pause 1.5 s*
- `home_jun_kao_snack.04` **Uncle Kao:** It was working a minute ago.
- **Sets:** `heard_home_jun_kao_snack`. The radio works again the next day. There is a new bag on it.

### `home_hui_jun_married` · What are you waiting for

- **Live there:** Ah-Hui, Jun, Maya. **Must have happened:** `a2_jun_told`.
- `home_hui_jun_married.01` **Ah-Hui:** That Maya is a nurse. She's sensible. She can carry a generator.
- `home_hui_jun_married.02` **Jun:** Ma. It's the end of the world.
- `home_hui_jun_married.03` **Ah-Hui:** So what are you waiting for?
- `home_hui_jun_married.04` **Jun:** Ma. She's in the next room.
- **Sets:** `heard_home_hui_jun_married`.

### `home_maya_hui_place` · The empty place

- **Live there:** Maya, Ah-Hui. **Must have happened:** `a2_kitchen_open`.
- `home_maya_hui_place.01` **Maya:** I'll wash his bowl for you, if you like.
- `home_maya_hui_place.02` **Ah-Hui:** It's clean.
- `home_maya_hui_place.03` **Maya:** I know. I dust Bea's picture every day. It's clean, too.
- *pause 2.0 s*
- `home_maya_hui_place.04` **Ah-Hui:** Take the towel, then. You dry.
- **Sets:** `heard_home_maya_hui_place`.

### `home_kao_lin_stool` · What the doctor owes

- **Live there:** Uncle Kao, Dr. Lin. **Must have happened:** `a2_lin_settled`, not `a2_kao_left`.
- `home_kao_lin_stool.01` **Uncle Kao:** They came through my door because of you, Doctor.
- `home_kao_lin_stool.02` **Dr. Lin:** Yes.
- *pause 1.0 s*
- `home_kao_lin_stool.03` **Uncle Kao:** Then you owe this building one stool. Red.
- `home_kao_lin_stool.04` **Dr. Lin:** I'll find you one.
- `home_kao_lin_stool.05` **Uncle Kao:** No hurry. You'll have to stay until you do.
- **Sets:** `heard_home_kao_lin_stool`.

### `home_hui_lin_night` · Counting

- **Live there:** Ah-Hui, Dr. Lin. **Must have happened:** `a2_lin_settled`; at night.
- `home_hui_lin_night.01` **Ah-Hui:** You don't sleep.
- `home_hui_lin_night.02` **Dr. Lin:** I'm counting. How many I treated, and how many I told the truth.
- `home_hui_lin_night.03` **Ah-Hui:** And?
- `home_hui_lin_night.04` **Dr. Lin:** The second number is smaller.
- *pause 1.2 s*
- `home_hui_lin_night.05` **Ah-Hui:** Then tomorrow you tell one more. Now dry those bowls. Not the one with the thread.
- **Sets:** `heard_home_hui_lin_night`.

### `home_maya_lin_names` · Number four

- **Live there:** Maya, Dr. Lin. **Must have happened:** `a2_lin_settled`; Dr. Lin has a notebook.
- `home_maya_lin_names.01` **Maya:** When you dream about them, what do you call them?
- `home_maya_lin_names.02` **Dr. Lin:** By their numbers.
- `home_maya_lin_names.03` **Maya:** Learn the names. It gets worse, and then it gets better.
- *pause 2.0 s*
- `home_maya_lin_names.04` **Dr. Lin:** Number four was Mr. Pan. He kept pigeons.
- **Sets:** `heard_home_maya_lin_names`.

## Lulu on the radio

Each is one segment of Midnight Taipei (`RadioSchedule`, channel "midnight", mode "in_order"): id, title, the flag after which it is on. The first six are about what the player did. The last two are there because they had to be.

### `radio_market` · Half sugar, less ice

- **After:** `a2_market_done`.
- `radio_market.01` **DJ Lulu:** The Linjiang night market held its barricade last night. This morning they were selling milk tea again. Half sugar, less ice. We're going to be fine, Taipei.

### `radio_bea` · For Bea

- **After:** `a2_lab_lead` (Zhen has been to the studio since he heard about the sum, and has told her).
- `radio_bea.01` **DJ Lulu:** This is for Bea, in Manila. I know you can't hear it. Your mother says the answer is four. She's still awake, honey.

### `radio_truck` · Evening collection

- **After:** `a2_truck_used`.
- `radio_truck.01` **DJ Lulu:** To whoever drove a garbage truck through Penglai's gate: forty people called to say thank you. Nine of them want to know when you're coming back.

### `radio_class` · All present

- **After:** `side_class_done`.
- `radio_class.01` **DJ Lulu:** Class three-two of Yonghe High. Thirty-one on the list, and thirty-one at breakfast. I've never read out anything I liked better.

### `radio_wharf` · The groom came by water

- **After:** `side_tickets_done`.
- `radio_wharf.01` **DJ Lulu:** There was a wedding in Tamsui. One table, and the groom came by water. The bride says you're all invited to the next one. The groom says, what next one?

### `radio_rice` · Grandma Lin's message

- **After:** `side_rice_open`:
- `radio_rice.01` **DJ Lulu:** Grandma Lin in Songshan again. Hao is home. The door's still unlocked, and now there's chicken. Bring your own bowl.
- **After:** `side_rice_closed`:
- `radio_rice.02` **DJ Lulu:** Grandma Lin in Songshan says thank you. Her Hao is home. All the other Haos can go home, too. You know who you are.
- Both take the place of `radio.02`.

### `radio_tune` · Which song

- **After:** `a2_studio_done`. Its place is before radio_truck.
- `radio_tune.01` **DJ Lulu:** Tonight's question. What does the garbage truck play? Half of you say Für Elise. I say A Maiden's Prayer. This is how wars start, honey.

### `radio_typhoon` · An official announcement

- **After:** `a3_crossed`.
- `radio_typhoon.01` **DJ Lulu:** An official announcement. Tomorrow, work and classes are suspended in every district. All your life you've waited for me to say that. I'm sorry it's like this.

# PART D. Small local things

Not asked for in the brief; the owner asked for them on 26 December. They run through the whole game, need little, and can be left out one by one. **Nobody ever explains them.** Who does not know them sees an ordinary scene or a useful thing.

### `side_parcel` · A parcel for Auntie Hui

- **Where:** the FamiWay's back room; the flat. **Who:** Zhen, Ah-Hui; Jun, if he is alive.
- **Starts:** `a2_hospital_done` (and `a2_kitchen_open`, if `a2_jun_gone`). On the shelf of parcels nobody has collected, one has a prompt.
- `side_parcel.01` **Zhen:** Parcels nobody came for. This one's for Auntie Hui. It's from Jun.
- **Sets:** `side_parcel_found`. Take it to her. He says it the way he has said it a thousand times.
- `side_parcel.02` **Zhen:** Last three numbers of your phone, please.
- `side_parcel.03` **Ah-Hui:** What? Seven, seven, two. Why?
- `side_parcel.04` **Zhen:** Parcel for you. Sign here.
- *pause 2.0 s*
- **If** `a2_jun_alive`:
- `side_parcel.05` **Ah-Hui:** A warm belt. For my back. How much did you spend?
- `side_parcel.06` **Jun:** It was on sale, Ma.
- `side_parcel.07` **Ah-Hui:** Stupid boy. Which way up does it go?
- **If** `a2_jun_gone`:
- `side_parcel.08` **Ah-Hui:** He never called. But he remembered my back.  *(She puts it on, over her apron, and goes on cooking.)*
- **Sets:** `side_parcel_done`. She wears it from now on.

### `side_snack` · The green bag

- **What it is:** a bag of coconut corn puffs, green, an invented brand: **Good Good** (乖寶寶脆果). One lies on every machine that matters: the generator in B2 of Taipei 101, Lulu's transmitter, the bioreactor's panel in Nangang, the generator of the terminal in Keelung, the plane's instrument panel in Songshan. The FamiWay sells them (item `snack_green`, a use-by date on it). It must be green, and it must not be out of date.
- **What it does:** a generator with a bag that is out of date coughs, and stops once a day. Put a fresh one on it (prompt: *Change the bag*), and it runs. Nobody says that there is a connection.
- `side_snack.01` **Zhen:** Green bag. Coconut. Best before August. Well, no wonder.  *(At the generator in B2, before it runs. Not needed for the mission.)*
- `side_snack.02` **DJ Lulu:** Don't touch the bag, honey. That bag is my engineer.  *(If Zhen looks at the one on the transmitter; after a2_studio_done.)*
- `side_snack.03` **Zhen:** Green bag. In date. At least somebody here was a scientist.  *(At the bioreactor, after a2_doses.)*
- `side_snack.04` **Dr. Lin:** Leave the bag where it is, Zhen. I'm serious.  *(If he takes one off a machine while Dr. Lin is with him.)*
- **Sets:** `side_snack_b2`, when the bag in B2 has been changed.

### `side_welcome` · Welcome to FamiWay

- **What it is:** wherever a shop's door chimes and Zhen is inside, he says it before he can stop himself; also when what comes in is dead. At most once in ten minutes, in turn.
- `side_welcome.01` **Zhen:** Welcome to FamiWay. Sorry. Habit.
- `side_welcome.02` **Zhen:** Welcome. No. No, no, no.  *(When it is an infected.)*
- `side_welcome.03` **Zhen:** Welcome. We're closed.  *(When it is an infected, the next time.)*
- **Sets:** nothing.

### `side_umbrella` · The umbrella

- **What it is:** Zhen's umbrella, clear plastic, a strip of white tape on the handle with SU on it. Ah-Hui brings it back in `a1_prologue.10` and puts it in the stand by the door. From then on it is always somewhere else.

1. **The FamiWay, the next day** (`a1_fever_done`): the stand is empty.

- `side_umbrella.01` **Zhen:** Somebody took my umbrella. The world ends, and somebody still takes my umbrella.
- **Sets:** `side_umbrella_gone`.

2. **Seen, not said:** in the camp at the night market, going round a corner (act 2). On the promenade in Tamsui, from behind, in the rain (act 3). In the queue in Keelung, folded, on somebody's arm (act 3). It cannot be reached.
3. **Grandma Lin's umbrella stand** (`side_rice_home`). Prompt: *That's mine.*

- `side_umbrella.02` **Zhen:** That's my umbrella. It has my name on it.
- `side_umbrella.03` **Guest:** Is it? I took it from a man in Keelung. Somebody had taken mine.
- *pause 1.0 s*
- `side_umbrella.04` **Guest:** Take it, take it. Is it raining?  *(It is.)*
- **Sets:** `side_umbrella_back`. It stands in the flat, or in the cabin, the hold or the plane, whatever way out he takes.

### `side_receipt` · The receipt

- **What it is:** everybody in Taiwan keeps their receipts, because each one is a ticket in the state's lottery. Mr. Wu's from the first night lies by the till.

1. **The FamiWay** (`a1_fever_done`), prompt: *A receipt.*

- `side_receipt.01` **Zhen:** Mr. Wu's receipt. For a tea I gave him. He'll want that, for the draw.
- **Sets:** `side_receipt_kept` (an item, *Mr. Wu's receipt*).

2. **Midnight Taipei,** a segment after `a3_crossed`, title "The receipt lottery":

- `side_receipt.02` **DJ Lulu:** The machine at the tax office is still printing, bless it. So, the receipt lottery. Last three numbers: two, nine, one.
- **Sets:** `side_receipt_drawn`, when it has been heard.

3. When both are set, and Zhen looks at the item:

- `side_receipt.03` **Zhen:** Two, nine, one. Mr. Wu, you've won two hundred dollars. Now we only need a shop that's open.
- **Sets:** `side_receipt_won`. In the ending where the FamiWay opens again and Mr. Wu is the first in, it may lie on the counter. Nothing in the endings has to change for that.

### `side_mrt` · No eating in the station

- **Starts:** Zhen eats or drinks anything inside an MRT station or the tunnel. Once. **Who:** Zhen.
- `side_mrt.01` **Zhen:** Eating in the MRT. If the world ever comes back, that's a fine.
- **Sets:** `side_mrt_said`.

### `side_milktea` · Large, iced

- **Where:** the flat, mornings. **Who:** Ah-Hui, Zhen. **Starts:** `a2_market_done`, and if `a2_jun_gone`, also `a2_kitchen_open`. Once a day (prompt: *A large iced milk tea*). The lines once.
- `side_milktea.01` **Ah-Hui:** Large iced milk tea. Drink it slowly.
- **What it does:** stamina does not fall for three minutes. Two minutes after that his stomach speaks, and for a minute he cannot sprint, unless he finds a toilet.
- `side_milktea.02` **Zhen:** I should have drunk it slowly.
- **Sets:** `side_milktea_had`.

# PART E. Six easy side quests and five Easter eggs

Asked for by the owner on 26 December, after the rest. They use streets, rooms and people that the game has. Each can be left out by itself. As in Part D, **nobody explains the joke**. None of them starts while the kitchen is shut (`a2_kitchen_shut` without `a2_kitchen_open`).

### `side_envelope` · The Red Envelope

- **Where:** a pavement in Daan, on the way to Lulu's studio; the flat. **Who:** Zhen, Mr. and Mrs. Liao (both new), Ah-Hui.
- **Starts:** `a2_lab_done`, on the way to the studio, where Commander Ko's call is waiting; Zhen comes within 3 m of a red envelope that lies in the middle of the pavement, very clean, on a street where nothing else is.
- **Journal:** only once he has picked it up: *You picked it up.*

1. **The envelope.**

- `side_envelope.01` **Zhen:** A red envelope, on the pavement. No. No, no, no.  *(Who knows, knows. Who does not, sees a prompt.)*
- The prompt is *Pick it up*, like any other. One can walk past it for the whole game.

2. **Picked up.** On screen: *Inside: twelve hundred dollars, a lock of hair in red thread, and a date of birth.* Two old people come out of a doorway, in their best clothes, as fast as they can.

- **Sets:** `side_envelope_taken`.
- `side_envelope.02` **Mrs. Liao:** He picked it up! He picked it up!
- `side_envelope.03` **Mr. Liao:** Son-in-law!
- *pause 1.0 s*
- `side_envelope.04` **Zhen:** I was only going to hand it in.
- `side_envelope.05` **Mrs. Liao:** They all say that. How old are you? Have you eaten?
- *pause 0.8 s*
- `side_envelope.06` **Mr. Liao:** Our daughter's name is Shu-fen. She left us when she was twenty-four. That's a long time ago now.
- `side_envelope.07` **Mrs. Liao:** A girl who never married has no place on the family altar. There's nobody to light a stick for her. And we're old.
- `side_envelope.08` **Mr. Liao:** Four young men have picked it up this year. They ran. The last one ran very fast.
- `side_envelope.09` **Zhen:** What would I have to do?
- `side_envelope.10` **Mrs. Liao:** Keep her picture. One stick of incense at New Year. And say her name.
- **The choice** (DialogueBox; speaker Mrs. Liao, text: *Keep her picture. And say her name.*):
  - *Take the picture.* → `side_envelope_yes`
  - *Give the envelope back.* → `side_envelope_no`
- **If he takes it** (a small colour photograph: a young woman on a scooter, laughing at whoever holds the camera):
- *pause 1.5 s*
- `side_envelope.11` **Zhen:** Shu-fen. I'm Zhen. I work nights. I hope that's all right.  *(To the picture. He means it.)*
- `side_envelope.12` **Mrs. Liao:** She was never in bed before two. You'll get on.
- **If he gives it back:**
- `side_envelope.13` **Zhen:** I'm not well, sir. It wouldn't be fair to her.
- `side_envelope.14` **Mr. Liao:** That's an honest answer. The others only ran.  *(He shakes his hand, and puts the envelope back on the pavement, and straightens it.)*
- **Sets:** `side_envelope_done`.
- **Afterwards,** with `side_envelope_yes`: the picture stands on the shelf in the flat. Every third morning there is a pot of soup outside the door: *For our son-in-law. Too thin.* The next time Zhen comes home, Ah-Hui is holding the picture:
- `side_envelope.15` **Ah-Hui:** Who is this girl on my shelf?  *(Only with side_envelope_yes.)*
- `side_envelope.16` **Zhen:** My wife.  *(Only with side_envelope_yes.)*
- *pause 2.5 s*
- `side_envelope.17` **Ah-Hui:** Has she eaten?  *(Only with side_envelope_yes. From then on a very small bowl stands in front of the picture.)*
- With `side_envelope_no`: the envelope lies there again. He may pick it up a second time; then they only smile, and it begins at the choice.

### `side_screens` · Fix Your Window Screens

- **Where:** Lane A and the streets round it; the flat. **Who:** Zhen, Uncle Chiu (new), Ah-Hui.
- **Starts:** `a1_stool_seen`, by day. One hears it two streets away: a small blue van, at walking pace, a loudspeaker on the roof. Behind it, at the same pace, walk five of the dead.
- **Journal:** *The window-screen van still goes round. Its loudspeaker is dying.*
- `side_screens.01` **The van:** Fix your window screens! Screen doors! Change your glass!  *(The tape. Every twelve seconds, always the same.)*
- `side_screens.02` **The van:** Fix your window. Fix your. Fix.  *(The tape, when Zhen is within 15 m: slower and deeper each time.)*

1. **Deal with the five,** or walk beside the van. The driver leans out.

- `side_screens.03` **Zhen:** Uncle! Your loudspeaker's dying!
- `side_screens.04` **Uncle Chiu:** Thirty-eight years, and it dies now. Have you got batteries?
- `side_screens.05` **Zhen:** Don't they come after you?
- `side_screens.06` **Uncle Chiu:** They walk behind. Nobody ever stops me. It was the same before.
- **Sets:** `side_screens_met`.

2. **Two** `batteries` for him.

- *pause 0.8 s*
- `side_screens.07` **Uncle Chiu:** That's me, you know. On the tape.
- `side_screens.08` **Zhen:** Everybody in Taiwan knows that tape, Uncle.  *(Kindly. He does not believe a word.)*
- `side_screens.09` **Uncle Chiu:** It's me! Nineteen eighty-eight. I had a cold.
- `side_screens.10` **Zhen:** They had the same one in my grandpa's street. In Tainan.
- `side_screens.11` **Uncle Chiu:** I lent it to my cousin. He never gave it back.
- *pause 1.2 s*

3. He clears his throat, and takes his cap off.

- `side_screens.12` **Uncle Chiu:** Fix your window screens! Screen doors! Change your glass!  *(By himself, without the machine. It is exactly the same, cold and all.)*
- *pause 2.0 s*
- `side_screens.13` **Zhen:** It is you.
- `side_screens.14` **Uncle Chiu:** Thirty-eight years. You're the first one who let me finish.
- **Sets:** `side_screens_batteries`.

4. **He follows Zhen home** (prompt: *Come and look at our windows*), and is done in ten minutes; a fade.

- **Sets:** `side_screens_done`.
- **Afterwards:** the flat's windows have new glass, wire and a neat wooden bar; nothing breaks in through them any more, and noise from the flat carries half as far. Every third morning the van goes by. When Zhen is next in the flat:
- `side_screens.15` **Ah-Hui:** At last. Those mosquitoes were eating better than we were.

### `side_tofu` · Why They Avoid the Market

- **Where:** the night market, the end by the back lane (not the barricade, where the raids come). **Who:** Zhen, Auntie Kuei (new); Ah-Hui and Maya at home.
- **Starts:** `a2_market_done`; Zhen comes near her cart. It answers a rumour that the game has already: "The infected avoid the market after rain. Nobody knows why."
- **Journal:** *Auntie Kuei's cart has gone cold, and the dead are back at her end of the market. She says that the two belong together.*
- `side_tofu.01` **Auntie Kuei:** Can you smell anything? No? Then we've got a problem.
- `side_tofu.02` **Zhen:** What problem?
- `side_tofu.03` **Auntie Kuei:** My oil's cold. All week we had no trouble at this end. Now look.

1. In the back lane, three of them, nearer than they should be.

- `side_tofu.04` **Zhen:** They stay away because of the stinky tofu?
- `side_tofu.05` **Auntie Kuei:** The man upstairs moved out because of it. Now he wants the table next to me.
- `side_tofu.06` **Auntie Kuei:** After rain it's best. The air's wet. It sits in the street all night.
- **Sets:** `side_tofu_met`.

2. **Two** `scrap_wood` for the fire, and the jar from the cellar of the shop behind her. It is heavy, it has a cloth tied over it, and one must not run or jump with it, or it slops (and then everything keeps away from Zhen for a day, people as well).

- `side_tofu.07` **Auntie Kuei:** Don't drop the jar! That jar's older than you are!
- **Sets:** `side_tofu_jar`.

3. She lights the fire. The oil begins to talk. A slow green-brown haze goes down the street, and the three in the back lane turn round and leave, quite quickly.

- *pause 1.5 s*
- `side_tofu.08` **Zhen:** My eyes are watering.
- `side_tofu.09` **Auntie Kuei:** Good. Then it's ready.
- **Sets:** `side_tofu_done`. She gives him a box, and one more each day (item: *stinky tofu*).
- **The choice** comes with every box: *Eat it* (food, and a good deal of stamina) or *Carry it open* (for five real minutes no ordinary infected comes nearer than 6 m by itself; it does not help against one that is already after him, nor against people). The first time he eats it:
- `side_tofu.10` **Zhen:** It's better than it smells. Everybody says so, and everybody's right.
- **Afterwards:** that end of the market is quiet at night. In the rumours, "Nobody knows why" becomes "It's the tofu." The first time he comes into the flat with an open box:
- `side_tofu.11` **Ah-Hui:** Take that outside!  *()*
- *pause 1.0 s*
- `side_tofu.12` **Ah-Hui:** Did you get the pickled cabbage?
- `side_tofu.13` **Maya:** I was a nurse for twelve years. I need to stand by the window.  *(Straight after her, if Maya lives there.)*

### `side_vote` · Vote for Number Three

- **Where:** Lane A; the lobby. **Who:** Zhen, Mr. Hung (new), Uncle Kao, whoever lives in the flat.
- **Starts:** `a3_done`, by day; not any more once `a4_last_night_started` is set. Posters with a big number 3 and a man making a fist have hung in the lane since the first day. Now he comes himself, with a sash and a megaphone. He belongs to no party, and nobody asks.
- **Journal:** *Mr. Hung is still running for neighbourhood chief. He promises to mend the streetlamp.*
- `side_vote.01` **Mr. Hung:** Dear neighbours! Number three! Please, please, please! Number three!  *(Through the megaphone, bowing to every closed door.)*
- `side_vote.02` **Zhen:** Mr. Hung. I don't think there's an election.
- `side_vote.03` **Mr. Hung:** Nobody has told me officially.
- *pause 0.8 s*
- `side_vote.04` **Mr. Hung:** I lost to the same man four times. He left on the first day. This is my chance.
- `side_vote.05` **Zhen:** And what will you do for us?
- `side_vote.06` **Mr. Hung:** The streetlamp. It's been broken since before you moved in.
- **Sets:** `side_vote_met`.

1. **The lamp:** the box at its foot; one `batteries`, one `duct_tape`. Mr. Hung holds the ladder. It comes on. It lights the lane from the shop to the front door, and the dead do not like it.

- `side_vote.07` **Mr. Hung:** Dear neighbours! Number three has mended the streetlamp!  *(Through the megaphone, before Zhen is off the ladder.)*
- `side_vote.08` **Zhen:** Number three held the ladder.
- **Sets:** `side_vote_lamp`.

2. **The election,** in the lobby that evening: a tissue box with a slit, and a pencil on a string. Everybody who lives in the house comes down. Uncle Kao is in his place in the lobby, also if he has been across the river (`a2_kao_left`).

- **The choice** (at the box):
  - *Number three.* → `side_vote_three`
  - *Write in: Uncle Kao.* → `side_vote_kao`
- **If number three:**
- `side_vote.09` **Mr. Hung:** I won? By how many?
- `side_vote.10` **Zhen:** By all of them.
- *pause 2.0 s*
- `side_vote.11` **Mr. Hung:** I only have the speech for losing. I never wrote the other one.  *(He has it in his hand. It is very worn at the folds.)*
- **If Uncle Kao:**
- `side_vote.12` **Mr. Hung:** I lost to a man who wasn't even standing.
- `side_vote.13` **Uncle Kao:** No. I was sitting.
- **Sets:** `side_vote_done`.
- **Afterwards:** the lamp burns every night. With `side_vote_kao`, Uncle Kao wears the sash; if he is the one who stays behind at the end (`a4_final_choice.kao`), he is wearing it then. Mr. Hung goes round at eight each morning; the infected within 60 m of the lane are marked on the map until noon.
- `side_vote.14` **Mr. Hung:** Good morning, neighbours! Your chief reports. The lane is quiet. Mind the scooter by number nine.  *(With side_vote_three.)*
- `side_vote.15` **Mr. Hung:** Good morning, neighbours! Your deputy chief reports. The chief is having his tea.  *(With side_vote_kao.)*

### `side_roach` · It Flies

- **Where:** the flat's kitchen. **Who:** Ah-Hui, Uncle Kao, Zhen, and one other.
- **Starts:** `a2_bowl_given`; evening, Zhen is in the flat, both of them are there. Once.
- **Journal:** *It's in the kitchen.*
- `side_roach.01` **Ah-Hui:** Kao. Don't move. There's one on the wall.
- `side_roach.02` **Uncle Kao:** One what? Where's my stool?
- *pause 1.0 s*
- `side_roach.03` **Ah-Hui:** It's only a cockroach.
- `side_roach.04` **Uncle Kao:** Ha! In the army we used to

1. It opens its wings.

- `side_roach.05` **Uncle Kao:** It flies! It flies!
- `side_roach.06` **Ah-Hui:** Zhen! Slipper!

2. Uncle Kao is on the table. One would not have thought it of his knees. The music is the music of the raid. Only the **Divine Slipper** hits it; whatever else he throws or swings goes past. It always flies towards the face.

- `side_roach.07` **Zhen:** Grandpa. This is the big one.  *(As he throws the first time.)*

3. If it is not hit within 60 seconds, it goes behind the cupboard, and nobody can sleep in the flat until it has come out again (the prompt on the bed: *Not until somebody finds it*).

- `side_roach.08` **Ah-Hui:** Where did it go? Nobody sleeps until I've seen it.  *(Only if it gets away.)*

4. When it is hit:

- *pause 1.5 s*
- `side_roach.09` **Ah-Hui:** Get off my table.
- `side_roach.10` **Uncle Kao:** I was guarding the ceiling.
- **Sets:** `side_roach_done`.
- **Afterwards:** the print of a slipper on the kitchen wall. Nobody wipes it off: it is there for the others to see.

### `side_dice` · Dice for Sausages

- **Where:** the night market, a cart with a charcoal grill, a china bowl and four dice. **Who:** Zhen, A-Tu (new), a tired woman who does not speak.
- **Starts:** `a3_crossed`, at night, whenever he comes back to the market.
- **Journal:** *A-Tu rolls dice for his sausages. He has never lost.*
- `side_dice.01` **A-Tu:** One sausage, one tin. Or we roll for it. You win, you get two. I win, I keep the tin.

1. **Roll** (prompt: *Roll*; one tin of food, `canned_food`, a go). The dice ring in the bowl. A-Tu blows on his.

- `side_dice.02` **A-Tu:** Eighteen! Come on, eighteen!  *(Each time he rolls. He gets it, or whatever he needs.)*
- `side_dice.03` **Zhen:** You always win.
- `side_dice.04` **A-Tu:** Forty years. The gods like me.

2. After three goes, or if he only stands there for a minute: a woman with a thin coat rolls once, wins two sausages, says nothing, and goes.

- **Sets:** `side_dice_seen`.
- *pause 1.0 s*
- `side_dice.05` **Zhen:** She's won four nights running. With those dice.
- `side_dice.06` **A-Tu:** Lucky woman.
- *pause 1.5 s*
- `side_dice.07` **A-Tu:** You've got a jacket and a job. You lose. She's got nothing. She wins. That's how my dice work.
- **The choice** (DialogueBox; speaker A-Tu, text: *That's how my dice work.*):
  - *Put another tin down, and lose.* → `side_dice_lose`
  - *"Honest dice, please."* → `side_dice_honest`
- **If he loses:**
- `side_dice.08` **A-Tu:** Eighteen! Bad luck! And if you tell anybody, I'll have to be honest.
- **If honest dice:** he takes four others out of his apron. From now on the player wins as often as he loses.
- `side_dice.09` **A-Tu:** There. Honest dice. She'll lose, too, now. Happy?  *(Only with side_dice_honest.)*
  The next night the woman stands by the cart, and does not roll. Prompt: *Give A-Tu his old dice back.* That sets `side_dice_lose` after all, and he says his line.
- **Sets:** `side_dice_done`.
- **Afterwards,** with `side_dice_lose`: a sausage for Zhen on the house, once a day; he has to lose for it first.

## The five Easter eggs

### `side_greenman` · The little green man

- **Where:** one crossing on Xinyi Road whose lights still work. **Starts:** Zhen stands at the kerb at red for three seconds. Once.
- `side_greenman.01` **Zhen:** Red. I know. I know nobody's coming.
- If he waits until it is green, the little man walks, and for the last seven seconds he runs. If Zhen is half way across by then:
- `side_greenman.02` **Zhen:** All right, all right. I'm going.
- **Sets:** `side_greenman_seen`.

### `side_pineapple` · Pineapple cakes

- **Where:** 8F of Xinyi General, the nurses' station: an open box of pineapple cakes (food), a card, *Thank you for the night shift!* **Starts:** he takes it; then, at home, Jun sees it (`a2_jun_told`). If `a2_jun_gone`, it is only a box of cakes.
- `side_pineapple.01` **Jun:** Where did you get those?
- `side_pineapple.02` **Zhen:** The nurses' station. Eighth floor.
- *pause 1.2 s*
- `side_pineapple.03` **Jun:** Somebody brought pineapple cakes. To a night shift.
- **Sets:** `side_pineapple_seen`. He does not eat any.

### `side_pop` · The popped-rice machine

- **Where:** an iron pot on a cart, with a crank and a wire basket: one in the night market, one by the temple in Yonghe. **What it does:** put in rice, turn for ten seconds, let go. One bang, louder than any gun; every infected within 80 m goes to where it was. And a bag of popped rice (food). It can be used again after a day.
- `side_pop.01` **Zhen:** Cover your ears! It's going to bang!  *(Always, just before. Everybody of the living in earshot puts their hands over their ears.)*
- `side_pop.02` **Zhen:** And now they all look the same way.  *(The first time, after the bang.)*
- **Sets:** `side_pop_used`.

### `side_claw` · The claw machine

- **Where:** a row of claw machines in an open shop front in Xinyi. All are dark but one. In it, under a heap of plush pineapples, lies one first aid kit. A card: *Guaranteed at 200!* **Who:** Zhen.
- **What it does:** ten dollars a go. If the game has no coins, the coin tray is open and a go costs only time. The claw lets go every time, always at the same place, just before the hole. At the twentieth go it holds.
- `side_claw.01` **Zhen:** Ten dollars. How hard can it be?  *(The first go.)*
- `side_claw.02` **Zhen:** It had it. You saw that. It had it.  *(The fifth go. To nobody.)*
- `side_claw.03` **Zhen:** I'm not stopping now. That's how they get you.  *(The twelfth go.)*
- `side_claw.04` **Zhen:** Two hundred dollars, for a first aid kit. It's the best one I've ever had.  *(The twentieth.)*
- Or he breaks the glass: he has it at once, and everything in the street has heard it.
- `side_claw.05` **Zhen:** Sorry. I would have paid.  *(Only if he breaks it.)*
- **Sets:** `side_claw_done`.

### `side_noodles` · Straight from the bag

- **What it does:** `instant_noodles` can be eaten without water (the item's second action: *Crush it, add the powder, shake*): half the food, a little thirst, no time. **Who:** Zhen; Ah-Hui, if she is within 6 m. The lines once.
- `side_noodles.01` **Zhen:** Crush it, shake it, done. Every schoolbag in Taiwan had one of these.
- `side_noodles.02` **Ah-Hui:** That's not food! Come here! Sit!  *(Only if she is near.)*
- **Sets:** `side_noodles_eaten`.


# LISTS

## The side stories in the journal

Each is a mission: its id is the story's, `giver` "Side story", `sequential` true, `reward_flags` none (the last step sets the done flag). The description is the *Journal* text above.

| Mission | Step | Text in the tracker | Flag |
|---|---|---|---|
| side_lu | 1 | Uncle Kao has a question | `side_lu_asked` |
| | 2 | Follow Old Lu's rounds: the patrol box in the lobby | `side_lu_box_1` |
| | 3 | The patrol box on 89F | `side_lu_box_2` |
| | 4 | The patrol box in B2 | `side_lu_box_3` |
| | 5 | The guards' room in B2 | `side_lu_found` |
| | 6 | Go back to Uncle Kao | `side_lu_done` |
| side_cat | 1 | Ah-Hui hasn't slept | `side_cat_asked` |
| | 2 | See who feeds Mrs. Chou's cat (3F) | `side_cat_waited` |
| | 3 | Carry the General to Lulu's studio | `side_cat_done` |
| side_order | 1 | Look at the rider's phone | `side_order_phone` |
| | 2 | Read the notes on the three doors | `side_order_doors` |
| | 3 | Ask Ah-Hui for a congee, no scallions | `side_order_congee` |
| | 4 | Deliver order 2291 (fifth floor) | `side_order_done` |
| side_class | 1 | Auntie Chin is waiting for thirty-one guests | `side_class_asked` |
| | 2 | Go to Yonghe High | `side_class_heard` |
| | 3 | Find out who answers the register | `side_class_met` |
| | 4 | Bring class 3-2 to the temple | `side_class_done` |
| side_song | 1 | Somebody is whispering from the third floor | `side_song_asked` |
| | 2 | Ask the man next door | `side_song_bao` |
| | 3 | Loudspeaker, cable, petrol, gate | `side_song_ready` |
| | 4 | Bring Mrs. Tseng out, and shut the gate | `side_song_done` |
| side_agei | 1 | There is a light on Old Street | `side_agei_met` |
| | 2 | Carry the bowl upstairs | `side_agei_up` |
| | 3 | Talk to Mrs. Yeh | `side_agei_told` |
| | 4 | Bring food for three | `side_agei_done` |
| side_tickets | 1 | Talk to the bride on the wharf | `side_tickets_met` |
| | 2 | Wait with her until nine | `side_tickets_light` |
| | 3 | Answer the light | `side_tickets_met_groom` |
| | 4 | Stay for the wedding | `side_tickets_done` |
| side_table | 1 | Somebody is laying a table in the street | `side_table_met` |
| | 2 | Help Uncle Hsieh: rice, chopsticks, lanterns | `side_table_laid` |
| | 3 | Midnight: sit still | `side_table_sat` |
| | 4 | One bowl is left | `side_table_done` |
| side_ferry | 1 | Talk to the woman with the orange | `side_ferry_met` |
| | 2 | Find stall 56 | `side_ferry_name` |
| | 3 | Tell her the name | `side_ferry_done` |
| side_rice | 1 | See whether Hao got home | `side_rice_home` |
| | 2 | Hao is in the kitchen | `side_rice_empty` |
| | 3 | Fetch the meals from the catering truck | `side_rice_meals` |
| | 4 | Back to the table | `side_rice_done` |
| side_envelope | 1 | You picked it up | `side_envelope_done` |
| side_screens | 1 | Stop the window-screen van | `side_screens_met` |
| | 2 | Two batteries for the loudspeaker | `side_screens_batteries` |
| | 3 | Show him the windows at home | `side_screens_done` |
| side_tofu | 1 | Auntie Kuei can't smell anything | `side_tofu_met` |
| | 2 | Two pieces of wood, and the jar (don't run) | `side_tofu_jar` |
| | 3 | Light the fire | `side_tofu_done` |
| side_vote | 1 | Hear what number three has to say | `side_vote_met` |
| | 2 | Mend the streetlamp | `side_vote_lamp` |
| | 3 | Vote, in the lobby | `side_vote_done` |
| side_roach | 1 | It's in the kitchen | `side_roach_done` |
| side_dice | 1 | Roll for a sausage | `side_dice_seen` |
| | 2 | Talk to A-Tu | `side_dice_done` |

## What has to be built that is not there yet

- **Rooms:** the guards' room in B2 of Taipei 101 (only seen through a window); one corridor and one classroom of Yonghe High; two houses, a roof and a yard in Zhonghe; a shop with an upstairs room on Old Street; the street front of stall 56; Grandma Lin's flat. All lie in places the game has. If one of them is too much, tell the owner first.
- **People:** nineteen new ones (twenty-two rows in `voice_cast.csv`, the voices still empty; Auntie Fang, Uncle Chiu and Mr. Hung have two rows each, for the phone, the tape and the megaphone).
- **Things:** patrol box, logbook, guard's cap; the General and his basket; congee, a-gei; tape and tape deck; karaoke machine, lace cloth; moon blocks; bride's raincoat, red envelope, round table; twelve bowls, lanterns, gong; the list on the wall, oranges; trolley; parcel, belt; the green bag; umbrella; receipt; cup with tape, bowl with thread. For Part E: red envelope and photograph; the van; tofu cart, jar and box; sash, posters, megaphone, tissue box; one cockroach; sausage cart, bowl, dice; pineapple cakes; popped-rice machine; claw machine.
- **On the screen:** the countdown of the hospital's power.
- **Singing:** `side_song.09` and `side_song.10`, with `tools/voice/sing.py`.

## Please compare before building

The pack did not have the texts of three things that are in the game already: **the rider's phone (order 2291)**, **Mrs. Chou's note** and **the group chat of class 3-2**. Here it is assumed that (1) the order's customer is not named and the mother asks where he is; (2) the note says that the cat is fed until Friday; (3) the class writes that it is on its way to the temple. Where the present text says something else, the present text should be changed, or the owner asked.

## New flags, by scene

| Scene | Flags |
|---|---|
| a1_look | `a1_ting_saw` |
| a1_rules | `a1_rules_heard` |
| a1_cup | `a1_cup_seen` |
| a1_oil | `a1_oil_seen` |
| a1_sleeve | `a1_sleeve_seen` |
| a1_lu | `a1_lu_note` |
| a1_stool | `a1_stool_seen`, `a1_stool_new` |
| a2_victor_call | `a2_victor_called` |
| a2_maya_bite | `a2_maya_knows` |
| a2_bea | `a2_bea_known` |
| a2_power | `a2_power_heard`, `a2_power_out` |
| a2_lift | `a2_lift_seen` |
| a2_arm | `a2_hui_knows` |
| a2_jun | `a2_jun_told` |
| a2_bowl | `a2_bowl_given` |
| a2_kitchen | `a2_kitchen_shut`, `a2_kitchen_open` |
| a2_truck | `a2_lab_quiet`, `a2_truck_started`, `a2_truck_used` |
| a2_doses | `a2_batch14_seen` |
| a2_lin_flat | `a2_lin_settled` |
| a2_lin_leaves | `a2_lin_sent` |
| a2_lin_list | `a2_lin_list_read` |
| a2_kao | `a2_kao_left`, `a2_kao_stayed` |
| side_lu | `side_lu_asked`, `side_lu_box_1`, `side_lu_box_2`, `side_lu_box_3`, `side_lu_found`, `side_lu_order`, `side_lu_cap`, `side_lu_done` |
| side_cat | `side_cat_asked`, `side_cat_waited`, `side_cat_note_safe`, `side_cat_note_kao`, `side_cat_done` |
| side_order | `side_order_phone`, `side_order_doors`, `side_order_congee`, `side_order_told`, `side_order_phone_only`, `side_order_done` |
| side_class | `side_class_asked`, `side_class_heard`, `side_class_met`, `side_class_tape`, `side_class_zhen`, `side_class_done` |
| side_song | `side_song_asked`, `side_song_bao`, `side_song_ready`, `side_song_live`, `side_song_machine`, `side_song_done` |
| side_agei | `side_agei_met`, `side_agei_key`, `side_agei_son`, `side_agei_truth`, `side_agei_up`, `side_agei_told`, `side_agei_done` |
| side_tickets | `side_tickets_met`, `side_tickets_light`, `side_tickets_fire`, `side_tickets_boat`, `side_tickets_met_groom`, `side_tickets_1200`, `side_tickets_1400`, `side_tickets_done` |
| side_table | `side_table_met`, `side_table_laid`, `side_table_sat`, `side_table_grandpa`, `side_table_porter`, `side_table_ming`, `side_table_done` |
| side_ferry | `side_ferry_met`, `side_ferry_name`, `side_ferry_told`, `side_ferry_kept`, `side_ferry_done` |
| side_rice | `side_rice_home`, `side_rice_empty`, `side_rice_meals`, `side_rice_open`, `side_rice_closed`, `side_rice_done` |
| home_hui_kao_sugar | `heard_home_hui_kao_sugar` |
| home_hui_kao_stool | `heard_home_hui_kao_stool` |
| home_hui_maya_eaten | `heard_home_hui_maya_eaten` |
| home_hui_kao_quake | `heard_home_hui_kao_quake` |
| home_kao_maya_bowl | `heard_home_kao_maya_bowl` |
| home_kao_jun_army | `heard_home_kao_jun_army` |
| home_jun_kao_snack | `heard_home_jun_kao_snack` |
| home_hui_jun_married | `heard_home_hui_jun_married` |
| home_maya_hui_place | `heard_home_maya_hui_place` |
| home_kao_lin_stool | `heard_home_kao_lin_stool` |
| home_hui_lin_night | `heard_home_hui_lin_night` |
| home_maya_lin_names | `heard_home_maya_lin_names` |
| side_parcel | `side_parcel_found`, `side_parcel_done` |
| side_snack | `side_snack_b2` |
| side_umbrella | `side_umbrella_gone`, `side_umbrella_back` |
| side_receipt | `side_receipt_kept`, `side_receipt_drawn`, `side_receipt_won` |
| side_mrt | `side_mrt_said` |
| side_milktea | `side_milktea_had` |
| side_envelope | `side_envelope_taken`, `side_envelope_yes`, `side_envelope_no`, `side_envelope_done` |
| side_screens | `side_screens_met`, `side_screens_batteries`, `side_screens_done` |
| side_tofu | `side_tofu_met`, `side_tofu_jar`, `side_tofu_done` |
| side_vote | `side_vote_met`, `side_vote_lamp`, `side_vote_three`, `side_vote_kao`, `side_vote_done` |
| side_roach | `side_roach_done` |
| side_dice | `side_dice_seen`, `side_dice_lose`, `side_dice_honest`, `side_dice_done` |
| side_greenman | `side_greenman_seen` |
| side_pineapple | `side_pineapple_seen` |
| side_pop | `side_pop_used` |
| side_claw | `side_claw_done` |
| side_noodles | `side_noodles_eaten` |
