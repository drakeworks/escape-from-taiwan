# Escape from Taiwan: voice script

*Generated from `game/audio/voice/voice_lines.csv` by `tools/voice/generate_voice.py --script-md`. Edit the CSV, not this file.*

| Character | Voice | Speed | Pitch | Filter | Who |
|---|---|---|---|---|---|
| zhen | v11_65 | 1.0 | 0 | none | Su Zhen-wen (Zhen), 26 |
| ah_hui | v11_13 | 1.08 | 0 | none | Ah-Hui (阿惠), 58 |
| uncle_kao | v11_68 | 0.9 | 0 | none | Uncle Kao (高伯), 71 |
| survivor | v11_68 | 0.9 | 0 | none | Survivor (current game; becomes Uncle Kao in WP-071) |
| dr_lin | v11_33 | 1.05 | 0 | phone | Dr. Lin Yu-ting (林玉婷), 45 |
| dr_lin_room | v11_33 | 1.05 | 0 | none | Dr. Lin in person |
| dj_lulu | v11_50 | 1.08 | 0 | radio | DJ Lulu (露露) |
| dj_lulu_room | v11_50 | 1.08 | 0 | none | DJ Lulu in person |
| mother | v11_25 | 0.95 | 0 | phone | Zhen's mother (Los Angeles) |
| victor_tsai | v11_83 | 0.95 | 0 | phone | Victor Tsai (蔡維德), 55 |
| victor_room | v11_83 | 0.95 | 0 | none | Victor Tsai in person |
| commander_ko | v11_67 | 1.0 | 0 | loudhailer | Commander Ko (柯隊長) |
| ko_room | v11_67 | 1.0 | 0 | none | Commander Ko in person |
| penglai_soldier | v11_86 | 1.1 | 0 | none | Penglai Security soldier |
| maya | af_aoede | 1.0 | 0 | none | Maya Santos, 34 |
| captain_chen | v11_71 | 0.95 | -1 | none | Captain Chen (陳船長), 62 |
| amy_lo | v11_5 | 1.05 | 0 | none | Amy Lo (羅艾美), 31 |
| amy_radio | v11_5 | 1.05 | 0 | radio | Amy Lo over the handheld |
| master_wang | v11_84 | 0.9 | 0 | none | Master Wang (王師父) |
| colonel_ho | v11_60 | 0.97 | 0 | none | Colonel Ho (何上校) |
| colonel_ho_pa | v11_60 | 0.97 | 0 | pa | Colonel Ho on the harbour speakers |
| boss_fei | v11_88 | 1.05 | 0 | none | Boss Fei (飛哥) |
| grandpa | v11_101 | 0.88 | -1 | dream | Grandpa (阿公), in the fever dream |
| porter | v11_69 | 0.9 | 0 | none | Hospital porter |
| customer_wu | v11_59 | 1.0 | 0 | none | Mr. Wu, a regular |
| customer_ting | v11_40 | 1.08 | 0 | none | Ting, a student |
| jun | v11_96 | 1.0 | 0 | none | Jun (阿俊), Ah-Hui's son |
| news_anchor | v11_22 | 1.0 | 0 | pa | TV news anchor |
| announcer | bf_emma | 1.0 | 0 | pa | Emergency broadcast |
| a_ming | v11_90 | 1.12 | 0 | none | A-Ming (阿明), 27 |
| watch_auntie | v11_29 | 1.0 | 0 | none | Auntie Chin (陳阿姨), the Temple Watch |
| hao | v11_78 | 1.08 | 0 | none | Hao (阿豪), 19 |
| hao_truck | v11_78 | 1.08 | 0 | door | Hao inside the catering truck |
| bus_driver | v11_57 | 0.95 | 0 | none | Chen Mei-hui (陳美惠), 57 |
| rice_guest | v11_72 | 1.0 | 0 | none | A guest at Grandma Lin's table, 45 |

836 lines, 52.3 minutes of audio.

## survivor_intro

*game/dialogues/survivor_intro.tres · WP-053*

- `start` **Survivor:** You came back. It is quiet up here, for now.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)
- `follow` **Survivor:** Right behind you.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)
- `wait` **Survivor:** I will hold here. Do not be long.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)
- `need` **Survivor:** My neighbour is in pain. Two packs of painkillers would get her through the week.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)
- `give` **Survivor:** Thank you. I will not forget this.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)
- `after` **Survivor:** Here, take this. It was my mother's. She would want it to fight back.  
  (In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).)

## kiosk

*game/world/stores/store_kiosk.gd (news on the kiosk screen) · WP-116*

- `emergency` **Emergency broadcast:** Emergency broadcast. Residents of Xinyi District, stay indoors. Evacuation buses leave City Hall at six a.m. and six p.m.
- `emergency_2` **Emergency broadcast:** Emergency broadcast. Do not approach anyone who is bleeding or behaving aggressively. Lock your doors and wait for instructions.
- `news_1` **TV news anchor:** 本台快訊：信義綜合醫院今晚發生多起暴力事件，警方呼籲民眾遠離醫院周邊。  
  *Breaking news: several violent incidents at Xinyi General Hospital tonight. Police urge the public to stay away from the area.*
- `news_2` **TV news anchor:** 最新消息：捷運全線暫停營運。政府呼籲民眾待在室內，不要前往醫院。  
  *Latest: the MRT has stopped on every line. The government urges everyone to stay indoors and not to go to hospitals.*
- `news_3` **TV news anchor:** 台中、高雄、花蓮傳出類似病例。所有國內外航班即日起停飛。  
  *Similar cases are reported in Taichung, Kaohsiung and Hualien. All domestic and international flights are suspended from today.*

## a1_prologue

*Act 1, prologue: the last shift at the FamiWay, 22:00, rain · WP-071*

- `01` **Su Zhen-wen:** 歡迎光臨。 Welcome to FamiWay.  
  *Welcome! Welcome to FamiWay.*  
  (The door chime. Tired, automatic, friendly.)
- `02` **Mr. Wu:** Zhen. Is the coffee machine broken again?
- `03` **Su Zhen-wen:** Third time this week, Mr. Wu. Take a tea. It's on me.
- `04` **Mr. Wu:** You'll go broke being nice to people.
- `05` **Su Zhen-wen:** I'm already broke. Being nice is free.
- `06` **Ting:** Excuse me, do you have the spicy beef noodles? The big cup?
- `07` **Su Zhen-wen:** Second aisle, bottom shelf. The hot water's by the window.
- `08` **Ting:** Is the hospital thing near here? My bus goes past it.  
  (Looking at the kiosk news.)
- `09` **Su Zhen-wen:** Two blocks. Take the long way home tonight.
- `10` **Ah-Hui:** 阿振！ Your umbrella was in my shop again. What next, you forget your head?  
  *Zhen! Your umbrella was in my shop again. What next, you forget your head?*  
  [direction: speed 1.12; the text as written]  
  (Shaking out her umbrella. Scolding, fond.)
- `11` **Su Zhen-wen:** Thanks, Auntie Hui. You're closing late tonight.
- `12` **Ah-Hui:** Sirens all night. Who can sleep? Two tea eggs and the newspaper.
- `13` **Su Zhen-wen:** The paper's yesterday's.
- `14` **Ah-Hui:** Yesterday's news is still news, 小子.  
  *Yesterday's news is still news, kid.*
- `15` **Hospital porter:** Help me. Please. Lock the doors. Lock the doors!  
  (Staggering in, scrubs, bleeding from the arm.)
- `16` **Su Zhen-wen:** Sir? Sir, you're bleeding. Sit down, I'll call an ambulance.
- `17` **Hospital porter:** No ambulance. They're coming out of the wards. They bit everyone. They bit everyone.
- `18` **Ting:** What's wrong with him? His eyes are...
- `19` **Su Zhen-wen:** Everybody behind the counter. Now.
- `20` **Ah-Hui:** 天啊！ What is he doing? 阿振！  
  *Oh my god! What is he doing? Zhen!*  
  (Screaming.)
- `21` **Su Zhen-wen:** Back room! Mr. Wu, take Ting out the back door. Auntie, go!
- `22` **Mr. Wu:** Come on, kid. Move!
- `23` **Su Zhen-wen:** The shutter. Come on, come on, come on!
- `24` **Su Zhen-wen:** 啊！ 靠！ It bit me!  
  *Argh! Damn! It bit me!*  
  (Pain and shock.)
- `25` **Su Zhen-wen:** Stay down. Stay down!
- `26` **Su Zhen-wen:** Okay. Okay. It's just a scratch. It's just a scratch.  
  [direction: speed 0.92; spoken as "Okay. Okay. It's just a scratch... It's just a scratch."]  
  (Breathing hard, alone, the shutter down.)

## a1_fever

*Act 1: the fever, in Zhen's flat; the injection; the dream of Grandpa in Tainan · WP-071*

- `01` **Su Zhen-wen:** Ninety-nine percent battery. Zero bars. Great.
- `02` **Dr. Lin in person:** Open the door. I saw you on the stairs. I know you're bitten.  
  (Through the door, quiet and urgent.)
- `03` **Su Zhen-wen:** Who are you? Go away. I'm fine.
- `04` **Dr. Lin in person:** You're not fine. In four hours you won't be you. I can stop it. Open the door.
- `05` **Su Zhen-wen:** Show me your hands first.
- `06` **Dr. Lin in person:** My name is Lin Yu-ting. I'm a doctor. I made what's in your blood, so listen carefully.
- `07` **Dr. Lin in person:** This is PB-7S. It holds the infection back. It doesn't cure it. Roll up your sleeve.
- `08` **Su Zhen-wen:** You made what, exactly?
- `09` **Dr. Lin in person:** Later. This will burn, and then you'll have a fever. Don't fight the dreams.
- `10` **Su Zhen-wen:** Dreams? What dreams? Ah! That burns!
- `11` **Grandpa:** 阿振，閣咧睏？日頭曝尻川囉！  
  *Zhen, still asleep? The sun's shining on your backside!*  
  [direction: spoken as "阿振，還在睡？太陽曬屁股了！"]  
  (Taiwanese. The placeholder reads a Mandarin version; needs a Hokkien speaker.)
- `12` **Su Zhen-wen:** 阿公？ Grandpa? This is the house in Tainan.  
  *Grandpa? Grandpa? This is the house in Tainan.*  
  [direction: speed 0.9; spoken as "阿公？ ... Grandpa? This is the house in Tainan."]  
  (Dreamy, disbelieving.)
- `13` **Grandpa:** 人若欺負你，你就提這跤拖仔。  
  *If anyone picks on you, you take this slipper.*  
  [direction: spoken as "如果有人欺負你，你就拿這隻拖鞋。"]  
  (Taiwanese. Holding up the blue slipper, mock-stern.)
- `14` **Grandpa:** 拖仔飛出去，閻羅王嘛著驚！  
  *When this slipper flies, even the King of Hell runs!*  
  [direction: spoken as "拖鞋飛出去，閻羅王也會怕！"]  
  (Taiwanese. Laughing.)
- `15` **Su Zhen-wen:** Grandpa, I'm scared.  
  [direction: speed 0.85; spoken as "Grandpa... I'm scared."]
- `16` **Grandpa:** 驚啥？你是阮孫。去，起來。  
  *Scared of what? You're my grandson. Go on. Get up.*  
  [direction: spoken as "怕什麼？你是我的孫子。去，起來。"]  
  (Taiwanese. Gentle.)
- `17` **Dr. Lin in person:** Your fever broke. Good. You're still you.
- `18` **Dr. Lin in person:** Keep the doses cold. One every few days, or the fever comes back. And next time it won't leave.
- `19` **Su Zhen-wen:** How many are there?
- `20` **Dr. Lin in person:** Three here. The rest are in my office. Thirty-third floor of Taipei 101.
- `21` **Su Zhen-wen:** Of course they are.

## a1_morning

*Act 1: morning in Xinyi South; Uncle Kao in the lobby · WP-071*

- `01` **Su Zhen-wen:** The garbage truck still comes. The world ends, and the garbage truck still plays Für Elise.  
  [direction: spoken as "The garbage truck still comes. The world ends, and the garbage truck still plays fur a lease."]  
  (Für Elise said the English way.)
- `02` **Uncle Kao:** Halt! Who goes there? Identify yourself!
- `03` **Su Zhen-wen:** Uncle Kao, it's me. Zhen. Fourth floor.
- `04` **Uncle Kao:** Su from the fourth floor. You look terrible. Were you drinking?
- `05` **Su Zhen-wen:** Something like that. Why are you sitting in the lobby with a stool?
- `06` **Uncle Kao:** Thirty years I guard this building. Thirty years! You think some sick people make me leave my post?
- `07` **Uncle Kao:** In the army, we held a bridge for three days with one rifle and a pot of rice. This is nothing.
- `08` **Su Zhen-wen:** I'm going to make my flat safe. You should come upstairs.
- `09` **Uncle Kao:** My post is here. You bring me tea sometimes. Then we are even.

## a1_kao_pills

*game/dialogues/a1_kao_pills.tres · WP-071*

- `start` **Uncle Kao:** Su. Ah-Hui's back is bad again. She won't say it. Too proud, that one.
- `need` **Uncle Kao:** Two packs of painkillers. The clinic pharmacy on Xinyi Road, if those people haven't eaten the pharmacist.
- `look` **Su Zhen-wen:** I'll look.
- `give` **Uncle Kao:** Good boy. Your grandpa raised you right.
- `after` **Uncle Kao:** Here. My old knife from the army kitchen. Older than you, and still sharp. Don't lose it.
- `follow` **Uncle Kao:** I'm right behind you. Don't walk so fast, my knees are seventy-one.
- `wait` **Uncle Kao:** I hold here. Nobody passes.

## a1_supply

*Act 1: the Supply Run; Ah-Hui joins · WP-071*

- `01` **Su Zhen-wen:** Water, rice, a first aid kit. A normal shopping list. With those things outside.
- `02` **Ah-Hui:** 阿振！ You're alive! I thought those people got you at the store.  
  *Zhen! You're alive! I thought those people got you at the store.*
- `03` **Su Zhen-wen:** They tried. Auntie, come to my building. Uncle Kao's holding the lobby.
- `04` **Ah-Hui:** That old soldier? He can't hold a teacup. Fine. But I'm bringing my wok.
- `05` **Ah-Hui:** Look at this kitchen. Instant noodles, beer, one egg. 夭壽喔！  
  *Look at this kitchen. Instant noodles, beer, one egg. Unbelievable!*  
  [direction: speed 1.12; the text as written]
- `06` **Ah-Hui:** From today, this is a breakfast shop. Nobody fights on an empty stomach.
- `07` **Su Zhen-wen:** Yes, Auntie.
- `08` **Ah-Hui:** 吃飽了沒？ No? Sit. Eat first, then go fight your monsters.  
  *Have you eaten? No? Sit. Eat first, then go fight your monsters.*  
  (Her greeting every morning at the safehouse.)

## a1_rage

*Act 1: infected break into the building; Uncle Kao and the red stool (Uncle Rage) · WP-071*

- `01` **Uncle Kao:** They're in the stairwell! Su! Get behind me!
- `02` **Uncle Kao:** 來啊！來啊！ You want my building? Come and take it!  
  *Come on! Come on! You want my building? Come and take it!*  
  (Roaring, swinging the stool.)
- `03` **Su Zhen-wen:** Uncle, you're going to get yourself killed!
- `04` **Uncle Kao:** Thirty years! Nobody passes!
- `05` **Uncle Kao:** Hah. Hah. You see? Nobody passes.  
  (Out of breath, triumphant.)
- `06` **Su Zhen-wen:** You just beat three of them with a plastic stool.
- `07` **Uncle Kao:** Red stool. Very strong. Every shop in Taiwan has one. Every uncle knows how to use it.
- `08` **Uncle Kao:** You hold it here, by the legs. Not too tight. You are angry, but your hands stay loose. Like this. 啪！  
  *You hold it here, by the legs. Not too tight. You are angry, but your hands stay loose. Like this. Pow!*
- `09` **Su Zhen-wen:** My arm is buzzing. Like the fever.
- `10` **Uncle Kao:** That is the anger. Good. Now use it.

## a1_tower

*Act 1: Taipei 101: the lobby note, the generator, 33F (Dr. Lin by phone) · WP-071*

- `01` **Dr. Lin Yu-ting:** Start in the lobby. Look for anything from security. They always leave themselves a way out.
- `02` **Su Zhen-wen:** A note. Old Kao, the radio is on eighty-nine, the generator is in B2. Signed, Old Lu.
- `03` **Su Zhen-wen:** Old Lu. Uncle Kao's friend. He made it this far.
- `04` **Su Zhen-wen:** Generator's running. Lights, lifts. And every one of them heard that.
- `05` **Dr. Lin Yu-ting:** Thirty-third floor. Penglai's offices. My notes are in the lab behind reception. The doses are in the cold room.
- `06` **Su Zhen-wen:** Penglai Biomedical. Healing Taiwan, one life at a time. Nice slogan.
- `07` **Su Zhen-wen:** A payment. Ten million to a family in Nangang, for their understanding. Fourteen months ago.  
  (Evidence 1.)
- `08` **Dr. Lin Yu-ting:** That was the first one. A technician. They told us it was a psychotic break.
- `09` **Su Zhen-wen:** You knew.  
  [direction: speed 0.85; spoken as "You knew."]
- `10` **Dr. Lin Yu-ting:** I knew enough. Not enough. Take the doses, Zhen. You can hate me later.  
  [direction: spoken as "I knew enough. ... Not enough. Take the doses, Zhen. You can hate me later."]

## a1_radio89

*Act 1: the emergency radio on 89F; DJ Lulu answers · WP-071*

- `01` **Su Zhen-wen:** Hello? Anyone? This is Taipei 101, eighty-ninth floor. Is anyone listening?
- `02` **DJ Lulu:** Well, hello, Taipei 101! You're live on Midnight Taipei, honey. I'm Lulu. Who's calling?
- `03` **Su Zhen-wen:** My name's Zhen. There are three of us in Xinyi South. Is anyone else out there?
- `04` **DJ Lulu:** More than you'd think. Fewer than I'd like. Stay on this frequency, Zhen. I'll keep the lights on if you keep breathing.  
  [direction: spoken as "More than you'd think. ... Fewer than I'd like. Stay on this frequency, Zhen. I'll keep the lights on, if you keep breathing."]
- `05` **DJ Lulu:** And to everyone else out there: you heard him. Xinyi's still got a pulse.

## a1_raid

*Act 1 ends: Penglai Security comes for Dr. Lin; the fight in the lanes · WP-071*

- `01` **Commander Ko:** Residents of Xinyi South. This is Penglai Security. We are looking for Doctor Lin Yu-ting.
- `02` **Commander Ko:** Hand her over, and nobody gets hurt. You have ten minutes.
- `03` **Dr. Lin in person:** They're here for me. Zhen, give me to them. It's the only way they'll leave you alone.
- `04` **Su Zhen-wen:** Not happening. Auntie, Uncle, the back stairs.
- `05` **Ah-Hui:** Penglai? The medicine company? 那些人...... They did this?  
  *Penglai? The medicine company? Those people... They did this?*
- `06` **Commander Ko:** Time's up. Teams one and two, go.
- `07` **Uncle Kao:** I'm staying. This is my building.
- `08` **Su Zhen-wen:** Uncle, no.
- `09` **Uncle Kao:** Go! Take the doctor. Thirty years, nobody passes. Go!
- `10` **Dr. Lin in person:** Where are we going?
- `11` **Su Zhen-wen:** Anywhere they're not.

## a2_tunnel

*Act 2 opens: through the MRT tunnels to Daan (WP-076 stage 1) · WP-076*

- `01` **DJ Lulu:** Midnight Taipei, still on the air. If the boy from Taipei 101 is listening: I'm in Daan, honey. Anhe Road, lane seventy-eight. The trains are dead, but the tunnels still go places.  
  (On the radio as Act 2 opens.)
- `02` **Dr. Lin in person:** Daan. The line runs under Xinyi Road all the way there. We walk.
- `03` **Dr. Lin in person:** Flood gates. There'll be a hand winch somewhere. Engineers never trust the power.  
  (At the gates.)
- `04` **Su Zhen-wen:** A crank handle. Let's hope it fits.  
  (The handle found.)
- `05` **Dr. Lin in person:** Faster, Zhen. Something on the other side heard that.  
  (While the winch turns.)
- `06` **Su Zhen-wen:** It's up. Stay close.  
  (The gates open.)
- `07` **Dr. Lin in person:** The roof's come down. There, the emergency exit. It should come out by the station.  
  (At the roof fall.)
- `08` **Su Zhen-wen:** Xinyi Anhe. Lane seventy-eight is right behind this.  
  (The shutter up.)
- `09` **Dr. Lin in person:** Find your DJ, Zhen. I'd like a room with a door that locks.

## a2_studio

*Act 2: DJ Lulu's studio in Daan, through the MRT tunnels · WP-076*

- `01` **DJ Lulu in person:** Well, look who crawled out of the MRT. Welcome to Midnight Taipei, Zhen. Mind the cables.
- `02` **Su Zhen-wen:** You run all this by yourself?
- `03` **DJ Lulu in person:** Me, a generator, two thousand records, and a cat who hates everyone. We're doing great.
- `04` **DJ Lulu in person:** People call in. They tell me where the water is, and where the bad places are. I tell everybody else. That's the job now.
- `05` **DJ Lulu in person:** And here's one for you. There are ships at Keelung. The coast guard is taking people. Nobody knows how many.
- `06` **Su Zhen-wen:** Keelung. That's the other side of the basin.
- `07` **DJ Lulu in person:** Then you'd better start walking, honey.
- `08` **DJ Lulu in person:** Now. A nurse keeps calling me from the Linjiang night market. They're holding it under the tarps, and every night the dead come for the lights. She says they need hands.  
  (WP-076 stage 2: the lead to the night market.)
- `09` **Su Zhen-wen:** The night market. Tell her I'm coming.
- `10` **Dr. Lin in person:** I'll stay here, if you'll have me. A door, a lock and a radio. It's more than I deserve.  
  (WP-076 stage 2: Dr. Lin hides at the studio.)
- `11` **DJ Lulu in person:** Stay as long as you like, doctor. The cat will hate you. Don't take it personally.

## a2_market

*Act 2: the night market; Maya; Tapioca Vortex · WP-073*

- `01` **Maya Santos:** Keep pressure on it. Both hands. Good. You're doing fine.
- `02` **Su Zhen-wen:** You're a nurse?
- `03` **Maya Santos:** A caregiver. Before that, a nurse, in Manila. Now? Whatever this is.
- `04` **Maya Santos:** My employer, Mrs. Hsu, turned on the first day. I was holding her hand.
- `05` **Su Zhen-wen:** I'm sorry.
- `06` **Maya Santos:** Don't be sorry. Be useful. They come at night, when the lights go on. Will you stay and help?
- `07` **Maya Santos:** My daughter is in Manila. She is nine. If your way out has a seat, I want it.
- `08` **Su Zhen-wen:** Then we're going the same way.
- `09` **Ah-Hui:** Milk tea, half sugar, less ice. Even at the end of the world, we have standards.
- `10` **Ah-Hui:** You shake it like this. Up, down, round and round. The pearls go everywhere. 小心！  
  *You shake it like this. Up, down, round and round. The pearls go everywhere. Careful!*
- `11` **Su Zhen-wen:** The pearls are spinning. Auntie, step back!

## a2_hospital

*Act 2: Xinyi General Hospital; Jun; evidence 2 · WP-074*

- `01` **Su Zhen-wen:** Xinyi General. Where it started.
- `02` **Dr. Lin Yu-ting:** The trial ward is on the eighth floor. The records room is next to the nurses' station. Be careful. Those patients were my patients.
- `03` **Ah-Hui:** Jun works here. Radiology. 阿俊...... He always forgets to call his mother.  
  *Jun works here. Radiology. Jun... He always forgets to call his mother.*  
  [direction: speed 0.92; spoken as "Jun works here. Radiology. ... 阿俊...... He always forgets to call his mother."]
- `04` **Jun:** Ma? Ma, is that you?  
  (If the player is fast enough: alive, hiding in radiology.)
- `05` **Ah-Hui:** 阿俊！ You stupid boy, you never call!  
  *Jun! You stupid boy, you never call!*  
  [direction: speed 1.12; the text as written]  
  (Crying and laughing.)
- `06` **Jun:** The phones are down, Ma. I'm sorry. I'm sorry.
- `07` **Su Zhen-wen:** Auntie. I'm sorry. It's his badge.  
  [direction: speed 0.88; spoken as "Auntie. ... I'm sorry. It's his badge."]  
  (If the player is too late.)
- `08` **Ah-Hui:** Give it to me. Give me his badge.  
  [direction: speed 0.88; spoken as "Give it to me. ... Give me his badge."]  
  (Quiet. No tears yet.)
- `09` **Su Zhen-wen:** A report from a care home in Wanhua. A patient attacked a nurse. Do not file. Five months ago.  
  (Evidence 2.)
- `10` **Dr. Lin Yu-ting:** I never saw that report. I swear to you.  
  [direction: speed 0.92; spoken as "I never saw that report. ... I swear to you."]
- `11` **Su Zhen-wen:** And they kept the trial going anyway.

## a2_lab

*Act 2: the Nangang lab; evidence 3; Victor Tsai's recording; the cure · WP-076*

- `01` **Su Zhen-wen:** Penglai's lab. Guards on every door.
- `02` **Su Zhen-wen:** The trial schedule. Signed off after both incidents. They knew, and they went ahead.  
  (Evidence 3.)
- `03` **Victor Tsai:** To all Penglai staff. What happened today is a tragedy. It is not our fault.  
  (A recording on a lab terminal.)
- `04` **Victor Tsai:** PB-7 is the future of medicine. Nothing that happens in this city changes that. Secure the samples. Secure the data. Then secure yourselves.
- `05` **Victor Tsai:** And find Doctor Lin. She is not well. She may say things that hurt us all.
- `06` **Dr. Lin Yu-ting:** PB-7C. The cure. It's real, Zhen. But it needs the bioreactor, my missing work, and your blood. Stabilised blood.  
  [direction: spoken as "PB-7C. The cure. ... It's real, Zhen. But it needs the bioreactor, my missing work, and your blood. ... Stabilised blood."]
- `07` **Su Zhen-wen:** So I'm the cure now.  
  [direction: speed 0.92; spoken as "So... I'm the cure now."]
- `08` **Dr. Lin Yu-ting:** You're the only person alive who might be.  
  [direction: speed 0.9; spoken as "You're the only person alive... who might be."]

## a2_lab_lead

*Act 2 stage 5: Lulu's lead to the Nangang lab · WP-076*

- `01` **DJ Lulu in person:** Got a call last night from a security guard who quit. Penglai is emptying its Nangang lab. Trucks every hour, all of them heading for the port.  
  (At the studio after the hospital.)
- `02` **Dr. Lin in person:** If they're moving the bioreactor, the trial schedule goes with it. That's the third piece. The one with signatures on it.
- `03` **Su Zhen-wen:** Then we get there before the last truck.
- `04` **Dr. Lin in person:** Commander Ko runs their security. He was army. He doesn't miss, and he doesn't get tired.
- `05` **DJ Lulu in person:** And I'll play something loud to cover your footsteps, honey. Figuratively.

## a2_lab_ko

*Act 2 stage 5: Commander Ko on the guards' radio at the lab · WP-076*

- `01` **Commander Ko:** Mr. Su. You walked across half of Taipei to visit us. I'm almost flattered.  
  (Heard on a dead guard's radio, or the lab's speakers.)
- `02` **Commander Ko:** Leave now, and you're a convenience store clerk who got lost. Stay, and you're a security problem.
- `03` **Su Zhen-wen:** I've dealt with worse customers.
- `04` **Commander Ko:** Take the papers. A clerk with a folder changes nothing.  
  (After evidence 3.)
- `05` **Commander Ko:** All teams. He's leaving by the loading dock. Do not let him reach the street.  
  (On the way out.)

## a2_lin_choice

*Act 2: Penglai's offer: Dr. Lin for the safehouse (the act's key choice) · WP-076*

- `01` **Commander Ko:** Mr. Su. Commander Ko. You have something of ours.  
  [direction: spoken as "Mister Sue. Commander Ko. You have something of ours."]
- `02` **Commander Ko:** Give us Doctor Lin, and we forget your safehouse exists. Your auntie, your old man. Everyone sleeps easy.
- `03` **Dr. Lin in person:** Do it, Zhen. I've earned it.
- `protect` **Su Zhen-wen:** She stays with us. Come and get her.
- `witness` **Su Zhen-wen:** Lulu knows someone in the coast guard. You're going to tell them everything, Doctor.
- `give_up` **Su Zhen-wen:** Where do you want her?  
  (Flat. Hating himself.)
- `protect_reply` **Dr. Lin in person:** Thank you. I don't deserve it.
- `witness_reply` **Dr. Lin in person:** A witness. Yes. That's something I can still be.
- `give_up_reply` **Dr. Lin in person:** It's alright. It's alright, Zhen.

## a2_lin_lead

*Act 2 stage 6: Ko's call comes to the studio · WP-076*

- `01` **DJ Lulu in person:** Zhen. There's someone on the emergency band asking for you. By name.  
  (Before a2_lin_choice.01.)
- `02` **Su Zhen-wen:** Put him through.

## a2_lin_after

*Act 2 stage 6: after the choice · WP-076*

- `protect_1` **Commander Ko:** Noted. Then we come for her, and for you.  
  (After a2_lin_choice.protect_reply.)
- `protect_2` **Maya Santos:** Good. If you'd given her up, I would have walked to Keelung alone.
- `witness_1` **DJ Lulu in person:** There's a woman at the coast guard station in Keelung who still answers my calls. I'll tell her to expect a doctor with a story.  
  (After a2_lin_choice.witness_reply.)
- `witness_2` **Dr. Lin in person:** They'll want everything. The care home report, the schedule, the payment record. All of it.
- `give_up_1` **Commander Ko:** A sensible man. The pickup is at the MRT exit at dawn. Bring her alone.  
  (After a2_lin_choice.give_up_reply.)
- `give_up_2` **Ah-Hui:** That woman saved your life, Zhen. Remember that tonight, when you try to sleep.  
  [direction: speed 0.92; spoken as "That woman saved your life, Zhen. ... Remember that tonight, when you try to sleep."]  
  (Quiet. She does not look at him.)

## a2_bridges

*Act 2 ends: the bridges close; crossing into New Taipei · WP-076*

- `01` **DJ Lulu:** Midnight Taipei, with bad news, as usual. The bridges are closing. If you're crossing the river, cross tonight.
- `02` **DJ Lulu:** And the coast guard says the last ships leave Keelung in about two weeks. Two weeks, Taipei. Start walking.
- `03` **Su Zhen-wen:** Pack what you can carry. We cross tonight.
- `04` **Uncle Kao:** Thirty years is enough. Somebody has to keep you children alive.  
  (Only if Zhen persuaded him to leave the building.)

## a3_temple

*Act 3: the Temple Watch in New Taipei; Master Wang; Amy Lo; Beehive Blast · WP-078*

- `01` **Master Wang:** Stop there. This is the Temple Watch. Show us your arms. Both of them.
- `02` **Su Zhen-wen:** We're not sick. We need somewhere to sleep, and medicine.
- `03` **Master Wang:** Everybody needs medicine. Not everybody respects the gods. Light some incense. Then we talk.
- `04` **Master Wang:** The fireworks were for the festival. Tonight we light them anyway. The gods like noise, and so do the dead.
- `05` **Master Wang:** Watch how the rack fires. Like bees from a hive. Stand close and you will feel it.
- `06` **Master Wang:** 年輕人，神明有在看。 Don't make me regret this.  
  *Young man, the gods are watching. Don't make me regret this.*
- `07` **Amy Lo:** You're the one from the radio. Zhen, right? Amy Lo. I fly cargo planes. Flew.
- `08` **Amy Lo:** There's a light aircraft at Songshan. Four seats. If someone fixes it and clears a runway, I can get it off the ground.
- `09` **Su Zhen-wen:** Only four seats?
- `10` **Amy Lo:** Four seats. I never said it was a good plan.

## a3_gate

*Act 3: the Temple Watch's gate · WP-212*

- `wang_1` **Master Wang:** That is one arm.
- `zhen_1` **Su Zhen-wen:** The other one's only sprained.  
  (The sleeve stays down.)
- `ming_1` **A-Ming:** Pa, look at him. He looks like somebody who falls off things.
- `ting_1` **Ting:** Zhen? I know him, Master Wang. He sells me my noodles.  
  (From behind the bars.)
- `wang_2` **Master Wang:** I didn't ask about noodles. Do you know his arm?
- `ting_2` **Ting:** It's sprained.  
  [direction: speed 0.92; the text as written]  
  (She saw it, the night the shutter came down. A moment too late.)

## a3_ming

*Act 3: inside the Watch's walls · WP-212*

- `01` **A-Ming:** Welcome, welcome! Don't mind Pa. He asks the gods about everything. I asked them about breakfast once. They said, wait.
- `zhen_1` **Su Zhen-wen:** What's that on your wrist?
- `02` **A-Ming:** This? Penglai's van came by, the fifth day. One shot, free, and you're safe. Pa says the gods don't do injections. I said, then the gods can have a day off.
- `zhen_2` **Su Zhen-wen:** And it works?
- `03` **A-Ming:** Not even a sneeze! They ran out right behind me. I got the last one. Lucky, ah?

## a3_ting

*Act 3: inside the Watch's walls · WP-212*

- `01` **Ting:** I said it was sprained. In front of a temple, Zhen.  
  [direction: speed 0.98; the text as written]
- `zhen_1` **Su Zhen-wen:** Thank you.
- `02` **Ting:** I saw your arm when the shutter came down. I've had a lot of nights to think about it.  
  [direction: speed 0.98; the text as written]
- `zhen_2` **Su Zhen-wen:** I take something for it. I'm not dangerous.
- `03` **Ting:** Then tell them that. Not me. Them.  
  [direction: speed 0.96; the text as written]
- `04` **Ting:** The aunties are teaching me to load the hives. Eight hundred rockets. They say I have good hands.  
  (She would rather talk about something else.)
- `after_told` **Ting:** You said it yourself. I'm glad I didn't have to.  
  (By the hives, after the night, if he owned up.)
- `after_outed` **Ting:** I'm not sorry I said it. I'm only sorry it took me so long.  
  (By the hives, after the night, if she had to say it for him.)

## a3_ming

*Act 3: the night of the fireworks; A-Ming · WP-212*

- `04` **A-Ming:** Ten days since that shot, Pa! Ten days, and not a sneeze. Admit it!  
  (Beside the hives, shouting, happy.)
- `05` **A-Ming:** Ha! Did you see that? Did you see that one? Pa, did you see. Did you...  
  [direction: spoken as "Ha! Did you see that? Did you see that one? Pa, did you see, did you"]  
  (It breaks off.)

## a3_fall

*Act 3: the night of the fireworks; A-Ming · WP-212*

- `wang_1` **Master Wang:** A-Ming?  
  [direction: speed 0.8; the text as written]
- `wang_2` **Master Wang:** He had no fever. I measured him this morning. I measure him every morning.  
  [direction: speed 0.82; the text as written]  
  (On his knees beside him.)
- `ting_1` **Ting:** Nobody bit him. He never left the gate.  
  [direction: speed 0.92; the text as written]
- `zhen_1` **Su Zhen-wen:** It's the band. Ten days. He counted them for us.  
  [direction: speed 0.92; the text as written]
- `auntie_1` **Auntie Chin:** Then who else? Who else here has something under his sleeve?
- `auntie_2` **Auntie Chin:** You. Show us your arms. Both of them, this time.
- `zhen_true` **Su Zhen-wen:** The first night. A doctor gave me something that holds it. I should have told you at the gate.  
  [direction: speed 0.93; the text as written]  
  (The sleeve goes up.)
- `wang_true` **Master Wang:** You lied at my gate. Now you tell the truth, tonight of all nights, when it can cost you everything. Stand with us. In the morning I will know what I think.  
  [direction: speed 0.86; the text as written]
- `zhen_lie` **Su Zhen-wen:** It's sprained. I told you.  
  [direction: speed 0.95; the text as written]
- `ting_2` **Ting:** No, it isn't. He was bitten the first night. I knew, and I said it was sprained. Zhen, show them.  
  [direction: speed 0.95; the text as written]  
  (Crying, and not stopping.)
- `wang_lie` **Master Wang:** Twice. Once at my gate, and once beside my son. Out.  
  [direction: speed 0.84; the text as written]
- `wang_out` **Master Wang:** My son would have had this gate open by now. He had it open for everybody. Come in. And roll that sleeve up.  
  [direction: speed 0.88; the text as written]  
  (Through the bars, when the lane is quiet.)
- `wang_in` **Master Wang:** You stood with us. He would have made a joke about your face.  
  [direction: speed 0.88; the text as written]  
  (At the gate, afterwards.)
- `wang_3` **Master Wang:** How many people did they give this to?  
  [direction: speed 0.86; the text as written]  
  (He holds out the blue band.)
- `zhen_2` **Su Zhen-wen:** Three hundred and forty.  
  [direction: speed 0.86; the text as written]
- `wang_4` **Master Wang:** Then somebody has to tell them. Take it. Show it to whoever still thinks he is lucky.  
  [direction: speed 0.88; the text as written]

## a3_industrial

*Act 3: the industrial zones: fuel, parts, a vehicle · WP-079*

- `01` **Su Zhen-wen:** Fuel, engine parts, a truck that starts. The shopping list, New Taipei edition.
- `02` **Maya Santos:** Smell that? Diesel. There's a tank somewhere close.
- `03` **Su Zhen-wen:** Forklift keys. Somebody left in a hurry.
- `04` **Master Wang:** You need a truck. The Zhonghe industrial park has fuel and parts, west along Yonghe Road. We went there before the dead did.  
  (Where the shopping list begins.)

## a3_roads

*Act 3: a truck, and two roads to the sea · WP-211*

- `01` **Master Wang:** The last ships go from Keelung, east past Taipei. The boats go from Tamsui, down the river. Now you can reach both. Come back and tell me which the gods preferred.  
  (Dry.)

## a3_tamsui

*Act 3: Tamsui; Captain Chen and the Golden Harvest · WP-079*

- `01` **Captain Chen:** Hey! You! You know engines? No? Then you know nothing. Hand me that wrench.
- `02` **Captain Chen:** The Golden Harvest. Thirty years at sea, never sank once. Now she sits on the sand like a fat cat.
- `03` **Captain Chen:** My crew. All gone. Turned. I couldn't even give them a burial at sea.  
  (The bluster drops.)
- `04` **Captain Chen:** You bring me diesel, and I take you anywhere the sea goes. Japan, even. 我發誓。  
  *You bring me diesel, and I take you anywhere the sea goes. Japan, even. I swear.*
- `06` **Captain Chen:** Let them hear! A boat wants hammering. You stop, she falls asleep.  
  (Not looking up.)
- `07` **Captain Chen:** Diesel! Good. That's her breakfast. Now a rope. Forty metres, new. The chandler on the wharf has it.
- `08` **Captain Chen:** Diesel and a rope, and then we go. What will you tie her up with, in Japan? Your shoelaces?
- `09` **Captain Chen:** Ah. New rope. Smell that.  
  [direction: speed 0.85; the text as written]  
  (Both hands full. The hammer is quiet.)
- `10` **Captain Chen:** What was what? The sea. A radio! I need a radio. The tackle shop, next door to the rope.  
  [direction: speed 1.08; the text as written]  
  (Too loud, too quick.)
- `11` **Captain Chen:** Then you know the way!
- `12` **Captain Chen:** A radio. Good. Good. Now I need. Now I need.  
  [direction: speed 0.78; the text as written]  
  (He has run out of things to need.)
- `13` **Captain Chen:** Fish.  
  [direction: speed 0.85; the text as written]
- `14` **Captain Chen:** Big fish.  
  [direction: speed 0.8; the text as written]
- `zhen_1` **Su Zhen-wen:** They can hear you all the way to the station.
- `zhen_2` **Su Zhen-wen:** You sail her on your own?
- `zhen_3` **Su Zhen-wen:** You said diesel, and then we go.
- `zhen_4` **Su Zhen-wen:** What was that?  
  [direction: speed 0.9; the text as written]
- `zhen_5` **Su Zhen-wen:** I was just there.
- `zhen_6` **Su Zhen-wen:** Captain. What's in the hold?  
  [direction: speed 0.88; the text as written]

## a3_hold

*Act 3: the hold of the Golden Harvest · WP-210*

- `01` **Captain Chen:** Get away from there.  
  [direction: speed 0.85; the text as written]  
  (Quiet, for once.)
- `02` **Captain Chen:** Ah-Fu. My engineer, twenty-six years. Rico, from Cebu. Budi, from Java, who can't swim.  
  [direction: speed 0.86; the text as written]
- `zhen_1` **Su Zhen-wen:** You said they were gone.  
  [direction: speed 0.9; the text as written]
- `03` **Captain Chen:** They are gone. And they are in there.  
  [direction: speed 0.82; the text as written]
- `04` **Captain Chen:** That one is A-Hai. He's my son.  
  [direction: speed 0.8; the text as written]  
  (After three knocks.)
- `05` **Captain Chen:** When he was small he played down there. When he wanted to come out, he knocked. Three times, so I'd know it was him.  
  [direction: speed 0.88; the text as written]
- `06` **Captain Chen:** He came home with a cloth round his hand. A net hook, he said. Forty years a fisherman, I know what a net hook does. I told him, be more careful.  
  [direction: speed 0.86; the text as written]  
  (He knew, and said nothing.)
- `07` **Captain Chen:** So I hammer. When I hammer, I don't hear him. And at night I sing, and he stops. They say there's nobody left inside. Then who stops?  
  [direction: speed 0.88; the text as written]
- `08` **Captain Chen:** I don't need a rope. I don't need a radio. I need that noise to stop, and I'm afraid of it stopping.  
  [direction: speed 0.84; the text as written]
- `09` **Captain Chen:** You're somebody's son. You tell me.  
  [direction: speed 0.84; the text as written]
- `zhen_arm` **Su Zhen-wen:** Mine was a net hook too.  
  [direction: speed 0.88; the text as written]  
  (Rolling up his sleeve.)
- `10` **Captain Chen:** How long?  
  [direction: speed 0.85; the text as written]
- `zhen_2` **Su Zhen-wen:** Since the first night. I take something for it.  
  [direction: speed 0.95; the text as written]
- `11` **Captain Chen:** And your people. They know?  
  [direction: speed 0.88; the text as written]
- `zhen_3` **Su Zhen-wen:** Not all of them.  
  [direction: speed 0.9; the text as written]
- `12` **Captain Chen:** Then tell them. Don't let them find out from the knocking.  
  [direction: speed 0.86; the text as written]
- `open` **Su Zhen-wen:** We open it. Together. And then we do it properly.  
  [direction: speed 0.9; the text as written]
- `open_reply` **Captain Chen:** Properly. Yes. I'll see to the lamp. When they come up, you take the others. A-Hai is mine.  
  [direction: speed 0.86; the text as written]
- `fu` **Captain Chen:** Ah-Fu.  
  [direction: speed 0.8; the text as written]  
  (As he climbs out.)
- `rico` **Captain Chen:** Rico.  
  [direction: speed 0.8; the text as written]  
  (As he climbs out.)
- `budi` **Captain Chen:** Budi.  
  [direction: speed 0.8; the text as written]  
  (As he climbs out.)
- `13` **Captain Chen:** That's him. He won't come up on his own. He's waiting for me to lift him out.  
  [direction: speed 0.84; the text as written]
- `14` **Captain Chen:** Go and look at the sea. Please.  
  [direction: speed 0.82; the text as written]
- `15` **Captain Chen:** 阿海。阿爸來了。  
  *A-Hai. Papa's here.*  
  [direction: speed 0.8; the text as written]  
  (From below, very quietly.)
- `shut` **Su Zhen-wen:** Leave it shut. He's your son. She's your boat.  
  [direction: speed 0.9; the text as written]
- `shut_reply` **Captain Chen:** Yes. Yes. He likes the sea. He'll be quiet, once we're out.  
  [direction: speed 1.0; the text as written]  
  (Relieved, too quickly.)
- `16` **Captain Chen:** If your people ask, it's fish.  
  [direction: speed 0.88; the text as written]
- `zhen_4` **Su Zhen-wen:** Fish.  
  [direction: speed 0.85; the text as written]

## a3_burial

*Act 3: the burial at the river mouth · WP-210*

- `01` **Captain Chen:** Ah-Fu. Rico. Budi. A-Hai.  
  [direction: speed 0.75; the text as written]
- `02` **Captain Chen:** The tide has turned. It takes them out past the light, where it's deep. I know the place. It's a good place.  
  [direction: speed 0.85; the text as written]
- `zhen_1` **Su Zhen-wen:** You never sing the last line.  
  [direction: speed 0.92; the text as written]
- `03` **Captain Chen:** No. It's the one about everybody coming home.  
  [direction: speed 0.84; the text as written]
- `04` **Captain Chen:** 一路好走。  
  *Go well, all of you.*  
  [direction: speed 0.75; the text as written]  
  (What one says to the dead.)
- `05` **Captain Chen:** This was A-Hai's. He never missed. It wants somebody to look after it.  
  [direction: speed 0.9; the text as written]  
  (He gives him the spear gun.)
- `06` **Captain Chen:** She has a captain again. When you want to go, I'm ready. And this time it's true.  
  [direction: speed 0.92; the text as written]

## chen_song

*Captain Chen's song: his own words and tune · WP-210*

- `1` **Captain Chen:** Harbour lights, harbour lights, one by one. Call the boats in, for the fishing is done.  
  (Sung (tools/voice/sing.py). By the hull, at night.)
- `2` **Captain Chen:** Leave me a lamp where the white waves foam.  
  (Sung. Here he always stops.)
- `3` **Captain Chen:** The Golden Harvest brings everyone home.  
  (Sung. The line he never sings, until the burial.)
- `all` **Captain Chen:** Harbour lights, harbour lights, one by one. Call the boats in, for the fishing is done. Leave me a lamp where the white waves foam. The Golden Harvest brings everyone home.  
  (Sung, to the end.)

## a3_road

*Act 3: the expressway and the tunnel to Keelung · WP-079*

- `01` **Su Zhen-wen:** The expressway. Every car in Taipei tried to leave on the same day.
- `02` **Amy Lo:** The tunnel's dark. Something is moving in there.
- `03` **Su Zhen-wen:** Keelung. Lit up like a fortress.

## a3_keelung

*Act 3: Keelung: the Port Authority, the Harbour Crew, Victor Tsai · WP-081*

- `01` **Colonel Ho:** Halt. Port Authority. Everyone goes through the check. The infected do not board. No exceptions.
- `02` **Colonel Ho:** Places on the ship are limited. Medics, engineers, families with children first. Everyone else waits.
- `03` **Boss Fei:** You want the Orient Star? Everybody wants the Orient Star. Fuel, medicine, gold. Or those little doses I hear about.
- `04` **Boss Fei:** I don't care who you are. I care what you pay.
- `05` **Victor Tsai in person:** Mr. Su. At last. You've been very hard to find.  
  [direction: spoken as "Mister Sue. At last. You've been very hard to find."]
- `06` **Victor Tsai in person:** You and I want the same thing. To leave. I can make that easy. A cabin, papers, a hot meal. All I need is a little of your blood.
- `07` **Su Zhen-wen:** You killed this city.  
  [direction: speed 0.9; spoken as "You killed this city."]
- `08` **Victor Tsai in person:** I tried to save it. The city didn't cooperate.
- `09` **Colonel Ho:** You've been checked. Don't make me regret it.  
  (After the check.)
- `10` **Colonel Ho:** Fever. Not today.  
  (The scanner beeps red.)

## a3_ho

*Act 3: Keelung, the Port Authority · WP-212*

- `01` **Colonel Ho:** On the third day I let one ferry go without a check. There was no time. It drifted back on the fifth. Two hundred and twelve people, and I gave the order myself. So I check.  
  [direction: speed 0.93; the text as written]
- `zhen_1` **Su Zhen-wen:** And the short line, over there?
- `02` **Colonel Ho:** Penglai's patients. Blue bands. My scanner says green, every one of them. They go first.

## a3_wu

*Act 3: Keelung, the short line; Mr. Wu · WP-212*

- `01` **Mr. Wu:** Zhen! From the FamiWay! You're alive! I still owe you for a tea!  
  [direction: speed 1.05; the text as written]
- `02` **Mr. Wu:** One shot, Zhen! They cured me. I was bitten, on Songren Road, right here. Look! Not even a scar.  
  (He holds up his wrist.)
- `zhen_1` **Su Zhen-wen:** When did they give it to you?  
  [direction: speed 0.94; the text as written]
- `03` **Mr. Wu:** Eight days ago. Why? You look like my doctor.
- `zhen_tell` **Su Zhen-wen:** It isn't a cure, Mr. Wu. It holds for ten days, and then it doesn't. You won't feel it coming.  
  [direction: speed 0.9; the text as written]
- `04` **Mr. Wu:** I've got a daughter in Tokyo. I rang her. I told her I was cured.  
  [direction: speed 0.88; the text as written]
- `zhen_dose` **Su Zhen-wen:** Take this. It's mine. It should buy you a week.  
  [direction: speed 0.92; the text as written]
- `05` **Mr. Wu:** A week. You know, a week is a lot, when you know it's a week.  
  [direction: speed 0.88; the text as written]
- `06` **Mr. Wu:** Two days, then. You always were honest about the dates on things.  
  [direction: speed 0.88; the text as written]  
  (If there is no dose to give.)
- `zhen_nothing` **Su Zhen-wen:** No reason. You look well, Mr. Wu.  
  [direction: speed 0.94; the text as written]
- `07` **Mr. Wu:** I feel well! I feel wonderful!

## a3_fei

*Act 3: Keelung, the Orient Star; Ah-Kuan · WP-212*

- `01` **Boss Fei:** See my brother, by the stores? Ah-Kuan. He had a bite on his leg you could put a fist in. Now he dances. You know what that cost me? One cabin.
- `zhen_1` **Su Zhen-wen:** How long has he had that band?  
  [direction: speed 0.94; the text as written]
- `02` **Boss Fei:** Nine days. Why?  
  [direction: speed 0.95; the text as written]
- `zhen_2` **Su Zhen-wen:** It lasts ten. The last man who wore this one was a friend's son.  
  [direction: speed 0.9; the text as written]  
  (A-Ming's band, on the table.)
- `03` **Boss Fei:** Ah-Kuan! Come here. No. Not here. Sit over there. Just sit down, will you?  
  (After a long look at the band.)
- `04` **Boss Fei:** If you're wrong, you swim to Japan. If you're right, I owe you. I hate owing.  
  [direction: speed 0.98; the text as written]

## a3_victor

*Act 3: Keelung, the Orient Star; Victor Tsai · WP-212*

- `01` **Victor Tsai in person:** You're looking at my wrist. The harbour, six days ago. Bitten to the bone. I was my own first customer in Keelung. How do I look?

## a3_lastship

*Act 3 ends: the last ship announced; every route in sight · WP-082*

- `01` **Colonel Ho on the harbour speakers:** Attention. The last evacuation ship sails as soon as her tanks are full. Places are limited. Checks are strict.
- `02` **Boss Fei:** The price just went up. Supply and demand, kid.
- `03` **Captain Chen:** One more part. The fuel pump. Then she floats.
- `chen_open` **Captain Chen:** One more thing. No, listen, this time it's true! The fuel pump. Then she floats.  
  (The hold is empty and he can laugh at himself.)
- `04` **Amy Lo:** I need a runway, Zhen. Two thousand metres with nothing on it. Easy, right?

## a3_line

*Act 3 ends: the Blue Line · WP-212*

- `pa` **Colonel Ho on the harbour speakers:** Blue bands to the front of the line. The terminal, desk one. Have your wrists ready.
- `zhen_1` **Su Zhen-wen:** Three hundred and forty people. Some of them have a day left. And nobody here knows it but me.  
  [direction: speed 0.93; the text as written]
- `zhen_ho_1` **Su Zhen-wen:** Colonel. The blue bands. Those people aren't cured.
- `ho_1` **Colonel Ho:** My scanner says green.
- `zhen_ho_2` **Su Zhen-wen:** There's nothing to scan. No fever, no wound. Ten days, and then it takes a minute. I've seen it. I've seen it happen in the middle of a sentence.  
  [direction: speed 0.94; the text as written]
- `ho_2` **Colonel Ho:** Two hundred and twelve.  
  [direction: speed 0.8; the text as written]  
  (To himself, looking at the water.)
- `ho_3` **Colonel Ho:** This is Ho. Close the terminal. All of the blue bands inside. Gently. Tell them it's a delay.  
  [direction: speed 0.94; the text as written]  
  (Into his radio.)
- `ho_4` **Colonel Ho:** Three hundred and forty people, behind that glass. Now you tell me, Mr. Su. What does one do with them?  
  [direction: speed 0.88; spoken as "Three hundred and forty people, behind that glass. Now you tell me, Mister Sue. What does one do with them?"]
- `zhen_ho_3` **Su Zhen-wen:** Let them telephone. And give me a few days.  
  [direction: speed 0.9; the text as written]
- `ho_5` **Colonel Ho:** I can give you three.  
  [direction: speed 0.88; the text as written]
- `lulu_1` **DJ Lulu:** Midnight Taipei, and whoever you are, it's past my bedtime.
- `zhen_2` **Su Zhen-wen:** Lulu, it's Zhen. Put me on the air. Now. Please.
- `lulu_2` **DJ Lulu:** You're on, honey. Everybody's listening.  
  [direction: speed 0.98; the text as written]
- `zhen_3` **Su Zhen-wen:** My name is Zhen. I sell noodles in Xinyi. If you have a blue band on your wrist, count the days. On the tenth you turn. There's no fever. You won't feel it coming.  
  [direction: speed 0.9; the text as written]
- `zhen_4` **Su Zhen-wen:** Find a room with a door that locks. Tell somebody your name. Please.  
  [direction: speed 0.86; the text as written]
- `ho_6` **Colonel Ho:** You told the whole island before you told me.  
  [direction: speed 0.94; the text as written]
- `ho_7` **Colonel Ho:** Good. I would have asked you to wait until morning.  
  [direction: speed 0.9; the text as written]  
  (Looking at what is left of the hall.)
- `wu_wave` **Mr. Wu:** See you in Okinawa, Zhen! The tea is on me!  
  (From the gangway.)
- `zhen_5` **Su Zhen-wen:** I didn't say anything. Nobody asked me.  
  [direction: speed 0.84; the text as written]  
  (To the water.)

## a4_plane

*Act 4: the plane at Songshan (WP-211: these were text only) · WP-211*

- `01` **Amy Lo:** Zhen! She's nearly flyable. Two drums of avgas from the fuel farm. The hand pump still works.  
  (Under the wing, glad to see him.)
- `02` **Amy Lo:** The magneto's shot, and the spares are in the parts cage. It's padlocked. And when I run her up, every dead thing on the field is going to hear it.
- `03` **Su Zhen-wen:** You fix planes too?
- `04` **Amy Lo:** I read the manual. Twice. It's a very boring manual.
- `05` **Amy Lo:** Not without the magneto. The parts cage, Zhen.  
  (When he tries the engine too early.)
- `06` **Amy Lo:** Hold this. No, the other one. Okay. Stand back. Clear prop!  
  (Then the engine.)
- `07` **Su Zhen-wen:** Here they come. Keep it running!  
  (Shouting over the engine.)
- `08` **Amy Lo:** She'll fly. Listen to that. She'll actually fly.  
  (The engine off, the quiet after.)
- `09` **Su Zhen-wen:** You're smiling.
- `10` **Amy Lo:** Don't tell anyone. Now all she needs is a runway.

## a4_runway

*Act 4: the runway at Songshan · WP-211*

- `01` **Amy Lo:** Not with that junk on the runway. Two cars, a baggage train, a catering truck. Push them onto the grass.
- `02` **Su Zhen-wen:** That's the last one. Somebody drove out here thinking they'd still make the flight.  
  (To himself, out of breath, the last wreck on the grass.)
- `03` **Amy Lo:** I'll taxi her to the threshold. Keep them off her, Zhen. If they get to the prop, we're done.  
  (Climbing in.)
- `04` **Amy Lo:** That's it. That's a runway. Everything else is yours to decide.  
  (Leaning out, the engine ticking.)
- `05` **Amy Lo:** Engine's warm. Whenever you're ready, Zhen.

## a4_papers

*Act 4: the ship's papers · WP-211*

- `05` **Colonel Ho:** Your papers are in order. The rest is the check at the gangway.

## a4_freighter

*Act 4: passage on the Orient Star · WP-211*

- `01` **Boss Fei:** We'll talk price when there's a ship to sell.

## keelung_offer

*Act 4: passage on the Orient Star · WP-211*

- `start` **Boss Fei:** Passage on the Orient Star. Fuel, medicine or doses. What are you paying with?

## a4_freighter

*Act 4: passage on the Orient Star · WP-211*

- `03` **Boss Fei:** Come back when you have it. I'm not a bank.
- `04` **Boss Fei:** Pleasure doing business. She sails at night. The Authority's searchlight doesn't like us, so somebody should have a word with it.  
  (Counting it twice.)
- `05` **Boss Fei:** You're paid up, kid. Be at the quay at night.
- `told` **Boss Fei:** Put that away. He went in the night, sitting where you told me to put him. Nobody else got hurt. Your cabin's paid for.  
  [direction: speed 0.95; the text as written]  
  (If Zhen told him what the band was. Not looking at him.)
- `untold` **Boss Fei:** My brother went for two of my men in the night. You looked at his wrist, that day. I saw you look. So for you it's double.  
  [direction: speed 0.93; the text as written]  
  (If Zhen said nothing.)

## a4_pump

*Act 4: the fuel pump · WP-211*

- `01` **Captain Chen:** That's the one! Keep it dry. It goes in when we sail, on the dawn tide.  
  (Turning the pump over in his hands.)
- `02` **Captain Chen:** The diesel's in her. Now the fuel pump.
- `03` **Captain Chen:** Diesel. Twenty litres at least. Then we talk about Japan.
- `chen_open` **Captain Chen:** Ah-Fu would have had it in before breakfast. Me, I'll need the tide and some bad language.
- `chen_shut` **Captain Chen:** And talk louder, when you stand there.  
  [direction: speed 0.9; the text as written]  
  (After three knocks.)

## a4_broadcast

*Act 4: the evidence reaches Lulu · WP-211*

- `01` **Su Zhen-wen:** The payoff. The care home. The schedule. And his orders, with his name on them.  
  (Laying them on the desk, one by one.)
- `02` **DJ Lulu in person:** Oh, honey. Give me a minute. No. No, I don't need a minute.  
  (She reads them twice.)
- `03` **DJ Lulu in person:** Good evening, Taiwan. No music tonight. Tonight I'm going to read you something.  
  (To the microphone.)

## a4_stay

*Act 4: staying for the cure · WP-211*

- `01` **Su Zhen-wen:** Her login still works. Six weeks of not sleeping, on one little drive.  
  (Dr. Lin's research copied from the server.)
- `02` **Su Zhen-wen:** Come on. Come on, you big ugly thing. There.  
  (The generator's cord; it runs.)
- `03` **Su Zhen-wen:** Batch fifteen. Awaiting source material. That's me. I'm the source material.  
  (The bioreactor's panel lights up.)

## a4_last_night

*Act 4: the last night; Commander Ko, then Victor · WP-088*

- `01` **Su Zhen-wen:** This is it. One way out. Let's make it count.
- `02` **Commander Ko in person:** Su Zhen-wen. You've had a good run. Mr. Tsai would like his property back.  
  [direction: spoken as "Sue Zhen-wen. You've had a good run. Mister Tsai would like his property back."]
- `03` **Su Zhen-wen:** I'm not anyone's property.
- `04` **Commander Ko in person:** Everyone is someone's property, in the end. Teams, take him alive.
- `05` **Commander Ko in person:** You're stronger than the reports said.  
  (Defeated.)
- `06` **Victor Tsai in person:** Enough. Mr. Su, one last offer. Your blood for a guaranteed cabin. You, and one person of your choice.  
  [direction: spoken as "Enough. Mister Sue, one last offer. Your blood for a guaranteed cabin. You, and one person of your choice."]
- `deal` **Victor Tsai in person:** A sensible man. I always liked sensible men.  
  (If Zhen takes the deal.)
- `arrest` **Victor Tsai in person:** You can't do this. Do you know who I am?
- `arrest_ho` **Colonel Ho:** Victor Tsai, you are under arrest. The evidence travels with you.
- `left` **Victor Tsai in person:** No. No, wait! Su! Su!  
  [direction: spoken as "No. No, wait! Sue! Sue!"]  
  (Left to the infected.)
- `wait` **Victor Tsai in person:** Take your time, Mr. Su. Not too much of it.  
  [direction: spoken as "Take your time, Mister Sue. Not too much of it."]  
  (If Zhen walks away from the offer.)
- `proof` **Colonel Ho on the harbour speakers:** On your word alone? No. Bring me the evidence, and I'll come and get him myself.  
  (On the radio, if Zhen lacks the evidence.)

## a4_final_choice

*Act 4: one place too few; volunteers · WP-089*

- `01` **Su Zhen-wen:** There's one place too few.  
  [direction: speed 0.9; spoken as "There's one place... too few."]
- `kao` **Uncle Kao:** Su. I stay. Somebody has to guard the building until you come back.
- `chen` **Captain Chen:** I have had my years at sea. Give my place to someone with more years left.
- `chen_open` **Captain Chen:** I've buried my boy. I can wait for a tide. Give my place to someone with more years left.  
  [direction: speed 0.9; the text as written]
- `chen_shut` **Captain Chen:** I can't come on your ship. You know what I've got in the hold. Give my place away.  
  [direction: speed 0.88; the text as written]
- `lin` **Dr. Lin in person:** Let me stay. It's my mess. I should be here when it's cleaned up.
- `accept` **Su Zhen-wen:** Thank you. I'll come back. I promise.
- `refuse` **Su Zhen-wen:** No. We all go, or we find another way.

## a4_endings

*Act 4: endings (section 9 of the bible) · WP-089*

- `evidence_1` **DJ Lulu:** This is Midnight Taipei, and tonight I'm reading you something different. These are Penglai Biomedical's own papers.
- `evidence_2` **DJ Lulu:** They knew. Twice. And they kept going. Remember that, Taiwan. Remember who paid.  
  [direction: speed 0.9; spoken as "They knew. ... Twice. And they kept going. ... Remember that, Taiwan. Remember who paid."]
- `ship` **Colonel Ho on the harbour speakers:** All passengers aboard. Cast off.
- `boat` **Captain Chen:** Hey-yah! The Golden Harvest is going home!  
  [direction: spoken as "Hey yah! The Golden Harvest is going home!"]
- `boat_shut` **Captain Chen:** Fish. It's only fish.  
  [direction: speed 0.78; the text as written]  
  (Somewhere off Yonaguni, to nobody.)
- `plane` **Amy Lo:** Rotate. Look down, Zhen. Say goodbye to the tower.
- `stay` **Su Zhen-wen:** 媽，是我。 I'm okay. I'm staying a little longer. I'll call you. I promise.  
  *Mom, it's me. I'm okay. I'm staying a little longer. I'll call you. I promise.*  
  [direction: speed 0.9; spoken as "媽，是我。 ... I'm okay. I'm staying a little longer. ... I'll call you. I promise."]  
  (His reply to his mother's last message (Stay, good).)

## phone_mum

*Zhen's mother's voice messages (arrive when the network flickers) · WP-070*

- `01` **Zhen's mother:** 振文，是媽媽。 I saw the news. Call me back. Please.  
  *Zhen-wen, it's Mom. I saw the news. Call me back. Please.*
- `02` **Zhen's mother:** The airlines say there are no flights. I'm calling everyone I know. Get off the island. Get to Japan, and I'll get you here.
- `03` **Zhen's mother:** I know we haven't talked. I know that's my fault. Just answer once. Just once.
- `04` **Zhen's mother:** They say the ships leave from Keelung. Are you going? Don't wait for anyone. Please don't wait.
- `05` **Zhen's mother:** I keep your room ready. It's silly. You've never even seen it.
- `06` **Zhen's mother:** Your grandpa would be so angry with me. He'd throw his slipper at me. I deserve it.

## phone_victor

*Victor Tsai's calls · WP-070*

- `01` **Victor Tsai:** Mr. Su. You don't know me, but you have something that belongs to my company.  
  [direction: spoken as "Mister Sue. You don't know me, but you have something that belongs to my company."]
- `02` **Victor Tsai:** Doctor Lin is a brilliant woman, and a sick one. Whatever she told you, she believes it. That's the tragedy.
- `03` **Victor Tsai:** Everyone has a price, Mr. Su. I'm a patient man. I'll wait to hear yours.  
  [direction: spoken as "Everyone has a price, Mister Sue. I'm a patient man. I'll wait to hear yours."]

## phone_lin

*Dr. Lin's calls between missions · WP-070*

- `01` **Dr. Lin Yu-ting:** How's the fever? Be honest. If your hands are shaking, take a dose now, not later.
- `02` **Dr. Lin Yu-ting:** You're past the safe point. I need you to take a dose. Please, Zhen.  
  [direction: speed 1.12; the text as written]
- `03` **Dr. Lin Yu-ting:** I didn't do this to make money. I did it because my father's heart gave out at fifty. I wanted to fix hearts. That's all.  
  [direction: speed 0.9; spoken as "I didn't do this to make money. ... I did it because my father's heart gave out at fifty. I wanted to fix hearts. ... That's all."]

## radio

*Midnight Taipei broadcasts (the radio, through the game) · WP-094*

- `01` **DJ Lulu:** Good evening, Taipei. This is Midnight Taipei, coming to you on a generator and a lot of instant coffee. If you can hear this, you're doing better than most.
- `02` **DJ Lulu:** Survivor message: Grandma Lin in Songshan says her grandson Hao should come home. The door's unlocked, and there's rice.
- `03` **DJ Lulu:** Public service announcement. They don't like bright lights, and they love loud noises. So no karaoke, Taipei. I know. I know.
- `04` **DJ Lulu:** Water report: the fountain in the park on Civic Boulevard still runs. Boil it. Seriously, honey, boil it.
- `05` **DJ Lulu:** The rumour mill says the army's coming. The rumour mill also says the army's gone. I'll believe it when they call in.
- `06` **DJ Lulu:** This next song goes out to everyone sleeping in a convenience store tonight. You know who you are.
- `07` **DJ Lulu:** Keelung update: the coast guard is checking everybody for bites. Don't lie to them, honey. They can tell.
- `08` **DJ Lulu:** Week two, Taipei. Still here. Still spinning records. Still waiting for your calls.
- `09` **DJ Lulu:** If you can hear me in New Taipei: the Temple Watch has medicine and fireworks, and they're grumpy about both. Bring incense.
- `10` **DJ Lulu:** That's Midnight Taipei for tonight. Lock your doors, count your people, and say their names out loud. Goodnight.  
  [direction: speed 0.95; spoken as "That's Midnight Taipei for tonight. Lock your doors, count your people... and say their names out loud. ... Goodnight."]

## bark_zhen

*Zhen in play: combat, survival, finds · WP-092*

- `spot_1` **Su Zhen-wen:** Here they come.
- `spot_2` **Su Zhen-wen:** There's one by the car.
- `spot_3` **Su Zhen-wen:** Easy. Easy. Don't see me.
- `spot_4` **Su Zhen-wen:** Too many. Back off, back off.
- `spot_5` **Su Zhen-wen:** 靠，又一個。  
  *Damn, another one.*
- `hit_1` **Su Zhen-wen:** Stay down!
- `kill_1` **Su Zhen-wen:** Got him.
- `kill_2` **Su Zhen-wen:** That's for the store.
- `kill_3` **Su Zhen-wen:** Sorry. Sorry.
- `hurt_1` **Su Zhen-wen:** Ah!
- `hurt_2` **Su Zhen-wen:** That's going to bruise.
- `low_health` **Su Zhen-wen:** I need to patch this up. Now.
- `reload` **Su Zhen-wen:** Come on, load, load!
- `no_ammo` **Su Zhen-wen:** Out of ammo. Great.
- `infection_up` **Su Zhen-wen:** The fever's coming back.
- `infection_high` **Su Zhen-wen:** Need a dose. Soon. Not now. Not now.
- `dose` **Su Zhen-wen:** Okay. Okay. That's better.
- `tired` **Su Zhen-wen:** So tired. Just five minutes.
- `hungry` **Su Zhen-wen:** I'm starving. Even an expired rice ball sounds good.
- `thirsty` **Su Zhen-wen:** I need water.
- `locked` **Su Zhen-wen:** It's locked.
- `stuck` **Su Zhen-wen:** This one's stuck.
- `empty` **Su Zhen-wen:** Nothing useful.
- `jackpot` **Su Zhen-wen:** Look at all this. Jackpot.
- `heavy` **Su Zhen-wen:** Too heavy. Something has to go.
- `batteries` **Su Zhen-wen:** Batteries. Nice.
- `listen` **Su Zhen-wen:** Quiet. Listen.
- `door` **Su Zhen-wen:** Was that a door?
- `rain` **Su Zhen-wen:** Rain's getting heavier.
- `power` **Su Zhen-wen:** The lights are on. Somebody's got power.
- `safehouse` **Su Zhen-wen:** Home. Sort of.
- `slipper` **Su Zhen-wen:** 阿公，幫幫我！  
  *Grandpa, help me!*
- `stool` **Su Zhen-wen:** Uncle, lend me your anger!
- `vortex` **Su Zhen-wen:** Half sugar, less ice!
- `beehive` **Su Zhen-wen:** Light it up!
- `death` **Su Zhen-wen:** No...

## bark_companions

*Companions in play and at the safehouse · WP-054*

- `hui_morning` **Ah-Hui:** 早安！ Breakfast is ready. Eat before it gets cold.  
  *Good morning! Breakfast is ready. Eat before it gets cold.*
- `hui_hurt` **Ah-Hui:** Aiyo, look at you. Sit. Sit! Let me see.
- `hui_scold` **Ah-Hui:** You call that rice? That's not rice, that's sand.
- `hui_danger` **Ah-Hui:** 阿振，後面！  
  *Zhen, behind you!*
- `hui_night` **Ah-Hui:** Lock the door. Twice. I'm counting.
- `kao_guard` **Uncle Kao:** Quiet night. Too quiet. In the army we'd say that means trouble.
- `kao_story` **Uncle Kao:** Did I ever tell you about the bridge? Three days. One rifle.
- `kao_danger` **Uncle Kao:** Contact! Front door! Nobody passes!
- `kao_tired` **Uncle Kao:** My knees are older than this building. Give me a minute.
- `maya_heal` **Maya Santos:** Hold still. This will sting.
- `maya_danger` **Maya Santos:** Zhen, on your left!
- `maya_night` **Maya Santos:** I'll take first watch. I don't sleep much anyway.
- `maya_daughter` **Maya Santos:** She'd be in school now. Grade four. She likes maths, can you believe it?
- `chen_sea` **Captain Chen:** Wind from the north. Good sailing tomorrow. Always tomorrow.
- `chen_after` **Captain Chen:** Listen. You hear that? No. Me neither.  
  [direction: speed 0.9; the text as written]  
  (By his boat, once the hold is empty.)
- `chen_danger` **Captain Chen:** Ha! Come on then, you ugly fish!
- `lin_dose` **Dr. Lin in person:** Let me check your eyes. Look at the light. Good.
- `lin_guilt` **Dr. Lin in person:** Every one of them was a patient once. I try to remember that.

## bark_penglai

*Penglai Security soldiers in combat · WP-081*

- `spot` **Penglai Security soldier:** Target sighted! Over there!
- `move` **Penglai Security soldier:** Move, move!
- `warn` **Penglai Security soldier:** He's infected. Watch his hands!
- `down` **Penglai Security soldier:** We have a man down!
- `reload` **Penglai Security soldier:** Reloading!
- `alive` **Penglai Security soldier:** Take him alive! Commander's orders!
- `search` **Penglai Security soldier:** Spread out. He's here somewhere.
- `retreat` **Penglai Security soldier:** Fall back! Fall back!
- `contact` **Penglai Security soldier:** Contact! He's inside the building!
- `infected` **Penglai Security soldier:** Infected, left side! Watch your fire!  
  (Stage 2: guards and infected aware of each other.)

## phone_la

*The call to Los Angeles, before the last night · WP-212*

- `01` **Zhen's mother:** Zhen-wen? Zhen-wen! Don't hang up. I've called this number four hundred times.
- `zhen_1` **Su Zhen-wen:** Mom.
- `02` **Zhen's mother:** You sound like your grandpa. Are you eating?
- `zhen_2` **Su Zhen-wen:** I work in a shop, Mom. It's mostly noodles.
- `03` **Zhen's mother:** They have a map on the news here. The whole island is grey. Zhen-wen. Are you sick?
- `zhen_tell` **Su Zhen-wen:** I was bitten, Mom. The first night. I take something for it. It holds.
- `04` **Zhen's mother:** Then you come here the way you are. Do you hear me? I'll be at the airport. I don't care what they say you are.
- `zhen_lie` **Su Zhen-wen:** No, Mom. I'm fine.
- `05` **Zhen's mother:** When you were six you stood at the door with your school bag on, and a fever of thirty-nine, and you said that. Word for word.
- `06` **Zhen's mother:** Listen. Every year I said, next year. So I'm going to say it now. Zhen-wen, I

## a4_ko

*Ko's men and their bands (the last night) · WP-212*

- `zhen_1` **Su Zhen-wen:** How long have you been wearing that, Commander?
- `01` **Commander Ko in person:** Wearing what?
- `zhen_2` **Su Zhen-wen:** The band. This one was a boy called A-Ming. He felt fine, too. He had it for ten days, and on the tenth he was laughing, and then he wasn't.
- `02` **Commander Ko in person:** A dead boy's bracelet. All that proves is that he's dead. Teams, take him alive.
- `zhen_3` **Su Zhen-wen:** It's their own paper. Batch fourteen. Fever, none. Day ten, all subjects. All of them.
- `03` **Commander Ko in person:** Mr. Tsai. What happens on day ten?  
  [direction: spoken as "Mister Chai. What happens on day ten?"]
- `victor_1` **Victor Tsai in person:** You have your orders, Commander.
- `04` **Commander Ko in person:** That isn't what I asked you.
- `05` **Commander Ko in person:** Seven days. The boys got theirs the day after.
- `06` **Commander Ko in person:** Lower them. All of you. Lower them.
- `07` **Commander Ko in person:** We need a door with a good lock on it, and three days to find one. He's yours, Mr. Su. Ask him about his own.  
  [direction: spoken as "We need a door with a good lock on it, and three days to find one. He's yours, Mister Sue. Ask him about his own."]

## a4_victor

*How many days, Victor? (the last night) · WP-212*

- `01` **Victor Tsai in person:** And I'll tell you who the blood is for. Three hundred and forty people are wearing one of these. With you, they live.
- `zhen_1` **Su Zhen-wen:** And without me?
- `02` **Victor Tsai in person:** Then I've killed them. I can add, Mr. Su. I have always been able to add.  
  [direction: spoken as "Then I've killed them. I can add, Mister Sue. I have always been able to add."]
- `lin_phone` **Dr. Lin Yu-ting:** How many days, Victor?
- `lin_car` **Dr. Lin in person:** How many days, Victor?
- `03` **Victor Tsai in person:** Yu-ting. Nine.
- `lin_phone_2` **Dr. Lin Yu-ting:** You took it on the Tuesday. You rang me, to tell me you weren't afraid. Count again.
- `lin_car_2` **Dr. Lin in person:** You took it on the Tuesday. You rang me, to tell me you weren't afraid. Count again.
- `04` **Victor Tsai in person:** Wednesday. Thursday. Friday.
- `05` **Victor Tsai in person:** Ten. It's ten.
- `06` **Victor Tsai in person:** Then we had better be quick, Mr. Su.  
  [direction: spoken as "Then we had better be quick, Mister Sue."]
- `07` **Victor Tsai in person:** It doesn't feel like anything. Tell her she was right. It doesn't feel like

## a4_final_choice

*One place too few: "I stay" · WP-212*

- `zhen_stay` **Su Zhen-wen:** I stay. Somebody has to open the shop in the morning.
- `stay_hui` **Ah-Hui:** Stupid boy. Stupid, stupid boy. You eat something hot before noon, you hear me?
- `stay_maya` **Maya Santos:** I'll tell them your name. Everywhere we land, I'll tell them.

## a4_night

*Night duty in the terminal's infirmary (the ship) · WP-212*

- `ho_1` **Colonel Ho:** Papers. Everybody asks me for papers. I had a list for that ferry, too. It was a very good list.
- `ho_2` **Colonel Ho:** There's an infirmary behind the screens in the hall. Nine beds, one nurse. Go and be of use until morning. Then ask me again.
- `maya_1` **Maya Santos:** Zhen! Don't stand there looking clean. Wash your hands.
- `zhen_1` **Su Zhen-wen:** You're supposed to be at home.
- `maya_2` **Maya Santos:** They asked for a nurse. I said I'd come if they stopped calling them cases. I need two first-aid kits, and I need the lights to stay on.
- `maya_3` **Maya Santos:** Good. That's bed four's leg. She'll dance on it.
- `maya_4` **Maya Santos:** Listen to that. I could kiss that generator.
- `maya_5` **Maya Santos:** Bed nine. Her name is Mei-hui. She drove a bus here for nineteen years. She has a blue band, Zhen. It's her tenth day, and she knows.
- `maya_nobody` **Maya Santos:** She walked off that ship this evening. She says a man on the quay looked at her wrist, and then he looked at the sea. She has been counting ever since.
- `maya_6` **Maya Santos:** She doesn't want medicine. She wants somebody to sit.
- `mei_1` **Chen Mei-hui:** Are you the one who sits? Then sit. Nobody stands on my bus.
- `zhen_2` **Su Zhen-wen:** Where does it go?
- `mei_2` **Chen Mei-hui:** The one oh three. From the station to Badouzi, and back. I can say every stop. Do you want to hear them?
- `zhen_3` **Su Zhen-wen:** All of them.
- `mei_3` **Chen Mei-hui:** Then do up that strap first. Tight. No, tight! I've had drunks on a Saturday, I know what a belt is for.
- `mei_4` **Chen Mei-hui:** Keelung Station. Renai Market. The Temple. Mind the step.
- `mei_5` **Chen Mei-hui:** The Fish Market. Then Bisha. That's where the schoolchildren get off. They never say thank you. One of them did, once.
- `mei_6` **Chen Mei-hui:** The museum. Then it's up the hill, and you come round the corner, and there's the water, and then it's
- `zhen_4` **Su Zhen-wen:** Badouzi.
- `maya_7` **Maya Santos:** Go and get some air, Zhen. I've done this before.
- `zhen_5` **Su Zhen-wen:** I said all of them.
- `maya_8` **Maya Santos:** Then hold her hand. The left one. I'll be quick.
- `zhen_6` **Su Zhen-wen:** I'll be outside.
- `ho_3` **Colonel Ho:** Bed nine.  
  [direction: speed 0.9; the text as written]
- `zhen_7` **Su Zhen-wen:** Chen Mei-hui. She drove the one oh three.
- `ho_4` **Colonel Ho:** Two hundred and twelve people, and I never asked for one name. That was the mistake. Not the order. The names.
- `ho_5` **Colonel Ho:** Here. These are yours. I don't write them from a list any more.

## a4_wreck

*The four wrecks and Hao (the plane) · WP-212*

- `zhen_1` **Su Zhen-wen:** There's a child's seat in this one. And the headlights are still switched on.
- `amy_1` **Amy Lo over the handheld:** I know. I saw them coming. They drove after us, down the runway, with their headlights on. As if we'd stop for them.
- `zhen_2` **Su Zhen-wen:** After who?
- `amy_2` **Amy Lo over the handheld:** The last flight out. I was on it, Zhen. I had a seat. I got up, and I said I'd left my bag, and I walked off it before they shut the doors.
- `zhen_3` **Su Zhen-wen:** Did you leave your bag?
- `amy_3` **Amy Lo over the handheld:** I didn't have a bag. I had the window seat. I was going to have to look at them.

## a4_hao

*The four wrecks and Hao (the plane) · WP-212*

- `01` **Hao inside the catering truck:** Is somebody there? If you're not dead, say something!
- `zhen_1` **Su Zhen-wen:** Something.  
  [direction: speed 0.85; spoken as "Something!"]
- `02` **Hao:** Oh, thank you. Thank you. I've got forty chicken with rice and nine vegetarian. You can have all of it. I never want to see another one.
- `zhen_2` **Su Zhen-wen:** How long have you been in there?
- `03` **Hao:** Two weeks, I think. I load the meals. I shut the door for one minute.
- `zhen_3` **Su Zhen-wen:** Is your name Hao?
- `04` **Hao:** How do you know that?
- `zhen_4` **Su Zhen-wen:** It's on the radio. Every night. Your grandma says the door's unlocked, and there's rice.
- `05` **Hao:** Rice.
- `06` **Hao:** She said that? Every night?
- `07` **Hao:** It's only over the wall. I could see our kitchen light from the loading bay. I'm going home. I'm going to eat the rice.
- `amy` **Amy Lo over the handheld:** Well. That's one of them.

## a4_stay

*The cure and the 340 (staying) · WP-212*

- `lin_1` **Dr. Lin Yu-ting:** It's running. I can hear it down the phone. Do you know what that is, Zhen? That's eleven litres of a second chance.
- `zhen_4` **Su Zhen-wen:** How many people is that?
- `lin_2` **Dr. Lin Yu-ting:** With your blood, forty by Friday. All three hundred and forty in nine days.
- `zhen_5` **Su Zhen-wen:** They haven't got nine days.
- `lin_3` **Dr. Lin Yu-ting:** Some of them have. For the rest I can stretch batch fourteen. I've known how for a month. Victor said it would confuse the customers.

## a4_endings

*The endings, watched · WP-212*

- `fei_told` **Boss Fei:** He was sick on every boat he ever got on, my brother. Every one. He would hate this.
- `fei_untold` **Boss Fei:** You never told me what you saw on his wrist. One day you will.
- `fei` **Boss Fei:** Japan by Thursday. Stand up straight when they look at you.
- `victor_hold` **Victor Tsai in person:** What day is it? Would somebody tell me what day it is?
- `victor_deal` **Victor Tsai in person:** Eleven. Do you see, Mr. Su? Eleven.  
  [direction: spoken as "Eleven. Do you see, Mister Sue? Eleven."]
- `wu` **Mr. Wu:** I still owe you for a tea.
- `wu_zhen` **Su Zhen-wen:** It's two, by now.
- `night` **Su Zhen-wen:** FamiWay. Good evening.
- `amy_mirror` **Amy Lo:** Don't look back, Zhen. I've done it for both of us.

## a1_look

*The story pack: The Last Shift: Ting looks back · WP-213*

- `01` **Ting:** Zhen? Your arm.  
  [direction: speed 0.9; spoken as "Zhen? ... Your arm."]  
  (Not loud. She has understood it before he has.)
- `02` **Mr. Wu:** Don't look back, kid. Go!  
  (Pulling her out by the sleeve.)

## a1_rules

*The story pack: The Fever: Dr. Lin's rules · WP-213*

- `01` **Dr. Lin in person:** Three rules. Your own cup. Your own towel. And nobody touches your blood. Not with one finger.
- `02` **Su Zhen-wen:** And what do I tell people?
- `03` **Dr. Lin in person:** Nothing, if you want to be here tomorrow. Frightened people don't ask twice.
- `04` **Dr. Lin in person:** Promise me, Zhen.  
  [direction: spoken as "Promise me. ... Zhen."]
- `05` **Su Zhen-wen:** My cup, my towel, my blood. I promise.

## a1_cup

*The story pack: A small moment: the cup · WP-213*

- `01` **Ah-Hui:** Why does this cup have tape on it?
- `02` **Su Zhen-wen:** It's cracked.
- `03` **Ah-Hui:** Then throw it away!
- `04` **Su Zhen-wen:** I like it.
- `05` **Ah-Hui:** He likes it. A cracked cup. Sit down. Eat.  
  (She puts it back on the shelf, exactly where it was.)

## a1_oil

*The story pack: A small moment: the green oil · WP-213*

- `01` **Ah-Hui:** You're holding that arm funny. Come here. I've got the green oil.
- `02` **Su Zhen-wen:** It's fine, Auntie. I slept on it.
- `03` **Ah-Hui:** Green oil is for everything. Headache, mosquito, broken heart. Give me the arm.
- `04` **Su Zhen-wen:** Uncle Kao's knees are much worse.
- `05` **Ah-Hui:** Kao! Sit down! Trousers up!
- `06` **Uncle Kao:** What did I do?

## a1_sleeve

*The story pack: A small moment: the sleeves · WP-213*

- `01` **Uncle Kao:** Long sleeves, Su. It's twenty-eight degrees.
- `02` **Su Zhen-wen:** I feel the cold.
- `03` **Uncle Kao:** Hm. At your age I slept in a river.  
  (He looks at the sleeve a little longer than he needs to.)

## a1_lu

*The story pack: The tower: the note has a name on it · WP-213*

- `01` **Su Zhen-wen:** He wrote, I'm still on duty. On duty where?

## a1_stool

*The story pack: After the Raid: somebody passed · WP-213*

- `01` **Su Zhen-wen:** Uncle. Your stool.
- `02` **Uncle Kao:** Somebody passed.  
  (Flat. He does not turn round.)
- `03` **Su Zhen-wen:** Are you hurt?  
  [direction: speed 0.88; spoken as "Are you... hurt?"]
- `04` **Uncle Kao:** I said what I said. Is there tea?
- `05` **Su Zhen-wen:** I'll bring you some. Then we're even.  
  (What he said to Zhen on the first morning (a1_morning.09).)
- `06` **Uncle Kao:** That's not my stool.  
  (Only if a stool is brought.)
- `07` **Uncle Kao:** Leave it there. I'll watch it for you.  
  (Only if a stool is brought.)

## a2_victor_call

*The story pack: Victor's first call · WP-213*

- `01` **DJ Lulu in person:** Zhen, wait. There's a man on the emergency band. He knows your name, and he said please. I don't like either.
- `02` **Su Zhen-wen:** Which company?
- `03` **Dr. Lin in person:** That was Victor. When he's kind to you, count your fingers.
- `04` **Su Zhen-wen:** How does he know my name?
- `05` **DJ Lulu in person:** You said it on my show, honey. From the eighty-ninth floor.  
  (Sorry about it.)

## a2_maya_bite

*The story pack: Under the Tarps: the bandage · WP-213*

- `01` **Maya Santos:** Sit. Who tied this?
- `02` **Su Zhen-wen:** I did. With one hand.
- `03` **Maya Santos:** I can see that.
- `04` **Maya Santos:** Keep it dry. Change it every morning. Long sleeves suit you.
- `05` **Su Zhen-wen:** Thank you.
- `06` **Maya Santos:** For what? I tied a bandage.

## a2_bea

*The story pack: Under the Tarps: the sum · WP-213*

- `01` **Su Zhen-wen:** What's her name?
- `02` **Maya Santos:** Bea. With every message she sends me a sum. To see if I'm still awake.
- `03` **Su Zhen-wen:** What's the last one?
- `04` **Maya Santos:** Forty people, and a boat that holds twelve. How many trips?
- `05` **Su Zhen-wen:** Four.
- `06` **Maya Santos:** I know it's four. I can't send it.

## a2_power

*The story pack: Where It Began: the clock on the wall · WP-213*

- `01` **DJ Lulu:** Listen, everybody. The generator at Xinyi General runs dry tonight. The doors in there have electric locks. When the power goes, they open.
- `02` **DJ Lulu:** If you've got somebody inside, you have ten hours. Not eleven, honey. Ten.
- `03` **Ah-Hui:** That's Jun's hospital. I'm going. Come or don't come.  
  (She has her coat on already.)
- `04` **DJ Lulu:** Xinyi General. Five hours.  
  (At five hours left.)
- `05` **DJ Lulu:** One hour, honey. If you're going, run.  
  (At one hour left.)
- `06` **DJ Lulu:** Those were the lights at Xinyi General. I'm sorry.  
  (At nought, if a2_jun_found is not set.)

## a2_lift

*The story pack: In the hospital's lift · WP-213*

- `01` **Su Zhen-wen:** One, two, three, five. They left out four. Bad luck, in a hospital.

## a2_arm

*The story pack: Where It Began: Ah-Hui sees the bite · WP-213*

- `01` **Jun:** Ma, wait. His arm. Look at his arm.
- `02` **Ah-Hui:** What is that? Zhen. What is that?
- `03` **Su Zhen-wen:** The first night. At the store.
- `04` **Ah-Hui:** You let me cook for you all week, and you said nothing?
- `05` **Su Zhen-wen:** I kept my own cup.
- `06` **Ah-Hui:** The cup with the tape.
- `07` **Su Zhen-wen:** I take something for it. Doctor Lin gives it to me. It holds.
- `08` **Ah-Hui:** He stays, Jun. I'm angry with him, and he stays.  
  (To Jun, who has stepped back.)
- `09` **Ah-Hui:** I came here for one boy. I'm not going home with none.  
  (Very quiet. She does up his cuff.)

## a2_jun

*The story pack: At home: whose shift it was · WP-213*

- `01` **Jun:** The porter, that night. A-Cai. The eighth floor wanted somebody to move a patient, and it was my turn.
- `02` **Jun:** I was eating. He said, finish your noodles, I'll go.
- `03` **Su Zhen-wen:** He got as far as my shop.
- `04` **Jun:** Did he say anything?
- `05` **Su Zhen-wen:** He told us to lock the doors.
- `06` **Jun:** They all had a blue band on, up there. The trial patients. I thought it was for the meals.

## a2_bowl

*The story pack: At home: the red thread, if Jun is alive · WP-213*

- `01` **Ah-Hui:** This bowl's yours. Red thread, so nobody takes it by mistake. The cup is in the bin.
- `02` **Su Zhen-wen:** I liked that cup.
- `03` **Ah-Hui:** Nobody liked that cup. Eat.

## a2_kitchen

*The story pack: At home: the day without a kitchen, if Jun is dead · WP-213*

- `01` **Maya Santos:** She's shut the kitchen. Nobody says a word about it today. There are crackers.
- `02` **Ah-Hui:** Sit. All of you. It's getting cold.
- `03` **Uncle Kao:** There's one bowl too many.
- `04` **Ah-Hui:** No, there isn't.
- `05` **Ah-Hui:** And this one's yours, Zhen. With the red thread. Eat.

## a2_truck

*The story pack: The Last Truck: evening collection · WP-213*

- `01` **Su Zhen-wen:** The garbage truck. He did his round every evening, until the tank was empty. The keys are still in it.
- `02` **Ah-Hui:** Wait! Wait! I've got two bags!
- `03` **Su Zhen-wen:** Auntie, this isn't. Fine. Throw them in.
- `04` **Ah-Hui:** And the kitchen waste? Where's the bucket for the kitchen waste?
- `05` **Su Zhen-wen:** Here they come. Everybody always comes.
- `06` **DJ Lulu:** Honey, is that you on Xinyi Road? I've had three calls. They want to know if you take glass.
- `07` **DJ Lulu:** That's the wrong tune, by the way. Where I grew up it's A Maiden's Prayer.
- `08` **Commander Ko:** Unidentified vehicle. Stop there. Is that a garbage truck?
- `09` **Su Zhen-wen:** Evening collection.
- `10` **Commander Ko:** It's Wednesday. There is no collection on Wednesday.
- `11` **Commander Ko:** All teams to the gate. All teams to the gate!

## a2_doses

*The story pack: The Last Truck: batch fourteen · WP-213*

- `01` **Su Zhen-wen:** Batch fourteen. Three hundred and forty doses. Released. Doctor, it says your cure is finished.
- `02` **Dr. Lin Yu-ting:** That's impossible. There is no cure yet.
- `03` **Su Zhen-wen:** The racks are empty. So what went out on the trucks?
- `04` **Dr. Lin Yu-ting:** I don't know. I don't know, Zhen.  
  (The first time she has said that.)

## a2_lin_flat

*The story pack: After the choice: protected · WP-213*

- `01` **Ah-Hui:** She eats here, she washes up here. Doctor or not.
- `02` **Dr. Lin in person:** I can wash up.
- `03` **Ah-Hui:** That's how you wash a test tube. That's a wok. Move over.

## a2_lin_leaves

*The story pack: After the choice: the witness · WP-213*

- `01` **Dr. Lin in person:** They're sending a car at four. I've packed. It's mostly paper.
- `02` **Su Zhen-wen:** Will they believe you?
- `03` **Dr. Lin in person:** I didn't believe me. For fourteen months.
- `04` **Dr. Lin in person:** Your doses, Zhen. Every few days. Don't be brave about it.

## a2_lin_list

*The story pack: After the choice: given up · WP-213*

- `01` **Su Zhen-wen:** She left me a list. Every dose, every day, up to New Year. Keep them cold, she says.
- `02` **Su Zhen-wen:** And at the bottom. Don't be angry with yourself, it brings the fever up.

## a2_kao

*The story pack: The bridges close: Uncle Kao · WP-213*

- `01` **Su Zhen-wen:** Uncle. We're crossing the river tonight.
- `02` **Uncle Kao:** Leave the stool on the stairs. Let them think I'm coming back.
- `03` **Uncle Kao:** My post is here, Su. Cross your river. I'll look after the door, and your letters.

## side_lu

*The story pack: Old Lu's Post · WP-215*

- `01` **Uncle Kao:** Su. You were in that tower. Did you see Old Lu?
- `02` **Su Zhen-wen:** Only his note. It had your name on it.
- `03` **Uncle Kao:** He owes me two hundred dollars, from the Mid-Autumn barbecue. Go and ask him for it.  
  (He is not asking about the money.)
- `04` **Su Zhen-wen:** A patrol box. He signed it. The world ended, and he still signed it.  
  (At the first box he opens, whichever it is.)
- `05` **Su Zhen-wen:** B2. Locked, from the inside. Signed.  
  (At B2, the last.)
- `06` **Su Zhen-wen:** Mr. Lu? Uncle Kao sent me. It's about two hundred dollars.
- `07` **Su Zhen-wen:** Thirty years of this book. Nothing to report. Nothing to report. And then four days of everything.
- `08` **Su Zhen-wen:** He stayed at his desk, Uncle. He locked every door in that building. His own was the last.
- `09` **Uncle Kao:** From which side?
- `10` **Su Zhen-wen:** From the inside.
- `11` **Uncle Kao:** This is the order to come home. This is the first night.
- `12` **Uncle Kao:** Fifty years I tell that story. He never laughed. I thought he was jealous.
- `13` **Uncle Kao:** Three days, on a bridge nobody wanted. And that old devil had the paper in his pocket, and he stayed.
- `14` **Uncle Kao:** So. I'm relieved.  
  (As a soldier says it.)
- `15` **Uncle Kao:** He was a terrible guard. He could sleep standing up.
- `16` **Uncle Kao:** Nobody passed?
- `17` **Su Zhen-wen:** Nobody passed.
- `18` **Uncle Kao:** Good. Then one of us held.
- `19` **Uncle Kao:** Did I ever tell you about the bridge? One night. The rest was stubborn.  
  (Only with side_lu_order.)

## side_cat

*The story pack: Fed Until Friday · WP-215*

- `01` **Ah-Hui:** That cat on the third floor sang all night. Two of those things were on our stairs, listening. Go and see if it's starving.
- `02` **Su Zhen-wen:** Mrs. Chou. The cat is fed until Friday. It isn't Friday any more.
- `03` **Su Zhen-wen:** You're not starving. You're enormous.
- `04` **Uncle Kao:** Halt! Who goes there? Oh. It's you.
- `05` **Su Zhen-wen:** I'm waiting to see who feeds the cat.
- `06` **Uncle Kao:** What cat?
- `07` **Su Zhen-wen:** Three floors, Uncle. With your knees.
- `08` **Uncle Kao:** Mrs. Chou asked me to watch the building. There's a cat in the building.
- `09` **Su Zhen-wen:** It's singing them up the stairs. It can't stay here.
- `10` **Uncle Kao:** Your radio woman has a door that locks. Take him there. And don't say it was me.
- `11` **DJ Lulu in person:** Oh no. No, honey. Mine doesn't like other cats. She doesn't like other anything.
- `12` **DJ Lulu in person:** Where is she? Is she under the desk? She has never been under the desk.
- `13` **DJ Lulu in person:** Well, General. You're on in five minutes.
- `14` **DJ Lulu:** A message for Xinyi South. The General is eating well. He looks at the door at half past ten.  
  (A radio segment, after side_cat_done; title "The General".)
- `15` **Uncle Kao:** It's for the news.  
  (Before anybody has asked. Only with side_cat_note_safe.)
- `16` **Uncle Kao:** Somebody wrote on Mrs. Chou's door. I have put it in the report.  
  (Only with side_cat_note_kao.)

## radio_market

*The story pack: Half sugar, less ice · WP-215*

- `01` **DJ Lulu:** The Linjiang night market held its barricade last night. This morning they were selling milk tea again. Half sugar, less ice. We're going to be fine, Taipei.

## radio_bea

*The story pack: For Bea · WP-215*

- `01` **DJ Lulu:** This is for Bea, in Manila. I know you can't hear it. Your mother says the answer is four. She's still awake, honey.

## radio_truck

*The story pack: Evening collection · WP-215*

- `01` **DJ Lulu:** To whoever drove a garbage truck through Penglai's gate: forty people called to say thank you. Nine of them want to know when you're coming back.

## radio_class

*The story pack: All present · WP-215*

- `01` **DJ Lulu:** Class three-two of Yonghe High. Thirty-one on the list, and thirty-one at breakfast. I've never read out anything I liked better.

## radio_wharf

*The story pack: The groom came by water · WP-215*

- `01` **DJ Lulu:** There was a wedding in Tamsui. One table, and the groom came by water. The bride says you're all invited to the next one. The groom says, what next one?

## radio_rice

*The story pack: Grandma Lin's message · WP-215*

- `01` **DJ Lulu:** Grandma Lin in Songshan again. Hao is home. The door's still unlocked, and now there's chicken. Bring your own bowl.
- `02` **DJ Lulu:** Grandma Lin in Songshan says thank you. Her Hao is home. All the other Haos can go home, too. You know who you are.

## radio_tune

*The story pack: Which song · WP-215*

- `01` **DJ Lulu:** Tonight's question. What does the garbage truck play? Half of you say Für Elise. I say A Maiden's Prayer. This is how wars start, honey.

## radio_typhoon

*The story pack: An official announcement · WP-215*

- `01` **DJ Lulu:** An official announcement. Tomorrow, work and classes are suspended in every district. All your life you've waited for me to say that. I'm sorry it's like this.

## side_parcel

*The story pack: A parcel for Auntie Hui · WP-215*

- `01` **Su Zhen-wen:** Parcels nobody came for. This one's for Auntie Hui. It's from Jun.
- `02` **Su Zhen-wen:** Last three numbers of your phone, please.
- `03` **Ah-Hui:** What? Seven, seven, two. Why?
- `04` **Su Zhen-wen:** Parcel for you. Sign here.
- `05` **Ah-Hui:** A warm belt. For my back. How much did you spend?
- `06` **Jun:** It was on sale, Ma.
- `07` **Ah-Hui:** Stupid boy. Which way up does it go?
- `08` **Ah-Hui:** He never called. But he remembered my back.  
  (She puts it on, over her apron, and goes on cooking.)

## side_snack

*The story pack: The green bag · WP-215*

- `01` **Su Zhen-wen:** Green bag. Coconut. Best before August. Well, no wonder.  
  (At the generator in B2, before it runs. Not needed for the mission.)
- `02` **DJ Lulu in person:** Don't touch the bag, honey. That bag is my engineer.  
  (If Zhen looks at the one on the transmitter; after a2_studio_done.)
- `03` **Su Zhen-wen:** Green bag. In date. At least somebody here was a scientist.  
  (At the bioreactor, after a2_doses.)
- `04` **Dr. Lin in person:** Leave the bag where it is, Zhen. I'm serious.  
  (If he takes one off a machine while Dr. Lin is with him.)

## side_welcome

*The story pack: Welcome to FamiWay · WP-215*

- `01` **Su Zhen-wen:** Welcome to FamiWay. Sorry. Habit.
- `02` **Su Zhen-wen:** Welcome. No. No, no, no.  
  (When it is an infected.)
- `03` **Su Zhen-wen:** Welcome. We're closed.  
  (When it is an infected, the next time.)

## side_umbrella

*The story pack: The umbrella · WP-215*

- `01` **Su Zhen-wen:** Somebody took my umbrella. The world ends, and somebody still takes my umbrella.
- `02` **Su Zhen-wen:** That's my umbrella. It has my name on it.
- `03` **A guest at Grandma Lin's table:** Is it? I took it from a man in Keelung. Somebody had taken mine.
- `04` **A guest at Grandma Lin's table:** Take it, take it. Is it raining?  
  (It is.)

## side_receipt

*The story pack: The receipt · WP-215*

- `01` **Su Zhen-wen:** Mr. Wu's receipt. For a tea I gave him. He'll want that, for the draw.
- `02` **DJ Lulu:** The machine at the tax office is still printing, bless it. So, the receipt lottery. Last three numbers: two, nine, one.
- `03` **Su Zhen-wen:** Two, nine, one. Mr. Wu, you've won two hundred dollars. Now we only need a shop that's open.

## side_mrt

*The story pack: No eating in the station · WP-215*

- `01` **Su Zhen-wen:** Eating in the MRT. If the world ever comes back, that's a fine.

## side_milktea

*The story pack: Large, iced · WP-215*

- `01` **Ah-Hui:** Large iced milk tea. Drink it slowly.
- `02` **Su Zhen-wen:** I should have drunk it slowly.

## home_hui_kao_sugar

*The story pack: Tainan · WP-215*

- `01` **Ah-Hui:** Who put sugar in my noodles?
- `02` **Uncle Kao:** He's from Tainan. It's not his fault.
- `03` **Ah-Hui:** There was sugar on the tomatoes. With soy sauce. And ginger!
- `04` **Su Zhen-wen:** That's how you eat tomatoes.
- `05` **Ah-Hui:** Kao. Hide the sugar.

## home_hui_kao_stool

*The story pack: The tape · WP-215*

- `01` **Ah-Hui:** Give me that stool. I've got tape.
- `02` **Uncle Kao:** It's not for sitting on any more.
- `03` **Ah-Hui:** Everything is for sitting on, if there's enough tape.
- `04` **Uncle Kao:** Not the yellow tape.
- `05` **Ah-Hui:** It's red. What do you think I am?

## home_hui_maya_eaten

*The story pack: Have you eaten · WP-215*

- `01` **Ah-Hui:** Have you eaten?
- `02` **Maya Santos:** We say that at home, too. The same words. It doesn't mean food.
- `03` **Ah-Hui:** Of course it means food.
- `04` **Maya Santos:** Yes, Auntie. I've eaten.
- `05` **Ah-Hui:** You haven't. Sit.

## home_hui_kao_quake

*The story pack: The lamp · WP-215*

- `01` **Uncle Kao:** Four point two.
- `02` **Ah-Hui:** Four point five. The lamp went round twice.
- `03` **Su Zhen-wen:** Shouldn't we get under the table?
- `04` **Uncle Kao:** For a four point two?
- `05` **Ah-Hui:** Hold the soup.

## home_kao_maya_bowl

*The story pack: The bowl with the thread · WP-215*

- `01` **Uncle Kao:** Why has the boy got his own bowl?
- `02` **Maya Santos:** He eats a lot.
- `03` **Uncle Kao:** In the army there was one who had his own bowl. Nobody asked. We took turns to wash it.
- `04` **Maya Santos:** And how was he?
- `05` **Uncle Kao:** Hungry. Like everybody.

## home_kao_jun_army

*The story pack: Four months · WP-215*

- `01` **Uncle Kao:** You did your service?
- `02` **Jun:** Four months, Uncle. I looked after the projector.
- `03` **Uncle Kao:** Four months! I've had colds that were longer than that.
- `04` **Jun:** It was a very old projector.

## home_jun_kao_snack

*The story pack: The green bag · WP-215*

- `01` **Jun:** Where's the green bag? There was a green bag on the radio.
- `02` **Uncle Kao:** The coconut one? I was hungry.
- `03` **Jun:** Uncle. That wasn't food. That was maintenance.
- `04` **Uncle Kao:** It was working a minute ago.

## home_hui_jun_married

*The story pack: What are you waiting for · WP-215*

- `01` **Ah-Hui:** That Maya is a nurse. She's sensible. She can carry a generator.
- `02` **Jun:** Ma. It's the end of the world.
- `03` **Ah-Hui:** So what are you waiting for?
- `04` **Jun:** Ma. She's in the next room.

## home_maya_hui_place

*The story pack: The empty place · WP-215*

- `01` **Maya Santos:** I'll wash his bowl for you, if you like.
- `02` **Ah-Hui:** It's clean.
- `03` **Maya Santos:** I know. I dust Bea's picture every day. It's clean, too.
- `04` **Ah-Hui:** Take the towel, then. You dry.

## home_kao_lin_stool

*The story pack: What the doctor owes · WP-215*

- `01` **Uncle Kao:** They came through my door because of you, Doctor.
- `02` **Dr. Lin in person:** Yes.
- `03` **Uncle Kao:** Then you owe this building one stool. Red.
- `04` **Dr. Lin in person:** I'll find you one.
- `05` **Uncle Kao:** No hurry. You'll have to stay until you do.

## home_hui_lin_night

*The story pack: Counting · WP-215*

- `01` **Ah-Hui:** You don't sleep.
- `02` **Dr. Lin in person:** I'm counting. How many I treated, and how many I told the truth.
- `03` **Ah-Hui:** And?
- `04` **Dr. Lin in person:** The second number is smaller.
- `05` **Ah-Hui:** Then tomorrow you tell one more. Now dry those bowls. Not the one with the thread.

## home_maya_lin_names

*The story pack: Number four · WP-215*

- `01` **Maya Santos:** When you dream about them, what do you call them?
- `02` **Dr. Lin in person:** By their numbers.
- `03` **Maya Santos:** Learn the names. It gets worse, and then it gets better.
- `04` **Dr. Lin in person:** Number four was Mr. Pan. He kept pigeons.
