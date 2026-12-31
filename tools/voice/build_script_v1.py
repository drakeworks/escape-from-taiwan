# Kept for the record: the one-off builder of voice_lines.csv v1 (WP-143). Edit the CSV directly now; running this again overwrites it.
# Builds game/audio/voice/voice_lines.csv: the full voice script v1 (WP-143), from the narrative bible v1.2.
import re, sys
sys.path.insert(0, "/home/claude/cogito-framework/tools/voice")
import generate_voice as g

F = ["id", "character", "language", "text", "tts_text", "subtitle_en", "subtitle_zh", "status", "source", "wp", "notes"]
rows = []
CJK = re.compile(r"[㐀-鿿]")

SCENES = {}   # scene -> (source, wp)
def scene(name, source, wp):
    SCENES[name] = (source, wp)

count = {}
def L(sc, ch, text, sub="", tts="", notes="", lang=None, node=None):
    count[sc] = count.get(sc, 0) + 1
    nid = node or "%02d" % count[sc]
    if lang is None:
        has_cjk = bool(CJK.search(text))
        has_lat = bool(re.search(r"[A-Za-z]", re.sub(r"\(.*?\)", "", text)))
        lang = "mixed" if has_cjk and has_lat else ("zh" if has_cjk else "en")
    src, wp = SCENES[sc]
    rows.append({"id": "%s.%s" % (sc, nid), "character": ch, "language": lang, "text": text, "tts_text": tts,
                 "subtitle_en": sub, "subtitle_zh": "", "status": "placeholder", "source": src, "wp": wp, "notes": notes})

# ---------------------------------------------------------------- in the game now
scene("survivor_intro", "game/dialogues/survivor_intro.tres", "WP-053")
for nid, t in [("start", "You came back. It is quiet up here, for now."), ("follow", "Right behind you."),
               ("wait", "I will hold here. Do not be long."),
               ("need", "My neighbour is in pain. Two packs of painkillers would get her through the week."),
               ("give", "Thank you. I will not forget this."),
               ("after", "Here, take this. It was my mother's. She would want it to fight back.")]:
    L("survivor_intro", "survivor", t, node=nid, notes="In the game now; WP-071 turns this into Uncle Kao (a1_kao_pills).")

scene("kiosk", "game/world/stores/store_kiosk.gd (news on the kiosk screen)", "WP-116")
L("kiosk", "announcer", "Emergency broadcast. Residents of Xinyi District, stay indoors. Evacuation buses leave City Hall at six a.m. and six p.m.", node="emergency")
L("kiosk", "announcer", "Emergency broadcast. Do not approach anyone who is bleeding or behaving aggressively. Lock your doors and wait for instructions.", node="emergency_2")
L("kiosk", "news_anchor", "本台快訊：信義綜合醫院今晚發生多起暴力事件，警方呼籲民眾遠離醫院周邊。",
  sub="Breaking news: several violent incidents at Xinyi General Hospital tonight. Police urge the public to stay away from the area.", node="news_1")
L("kiosk", "news_anchor", "最新消息：捷運全線暫停營運。政府呼籲民眾待在室內，不要前往醫院。",
  sub="Latest: the MRT has stopped on every line. The government urges everyone to stay indoors and not to go to hospitals.", node="news_2")
L("kiosk", "news_anchor", "台中、高雄、花蓮傳出類似病例。所有國內外航班即日起停飛。",
  sub="Similar cases are reported in Taichung, Kaohsiung and Hualien. All domestic and international flights are suspended from today.", node="news_3")

# ---------------------------------------------------------------- Act 1
scene("a1_prologue", "Act 1, prologue: the last shift at the FamiWay, 22:00, rain", "WP-071")
P = "a1_prologue"
L(P, "zhen", "歡迎光臨。 Welcome to FamiWay.", sub="Welcome! Welcome to FamiWay.", notes="The door chime. Tired, automatic, friendly.")
L(P, "customer_wu", "Zhen. Is the coffee machine broken again?")
L(P, "zhen", "Third time this week, Mr. Wu. Take a tea. It's on me.")
L(P, "customer_wu", "You'll go broke being nice to people.")
L(P, "zhen", "I'm already broke. Being nice is free.")
L(P, "customer_ting", "Excuse me, do you have the spicy beef noodles? The big cup?")
L(P, "zhen", "Second aisle, bottom shelf. The hot water's by the window.")
L(P, "customer_ting", "Is the hospital thing near here? My bus goes past it.", notes="Looking at the kiosk news.")
L(P, "zhen", "Two blocks. Take the long way home tonight.")
L(P, "ah_hui", "阿振！ Your umbrella was in my shop again. What next, you forget your head?",
  sub="Zhen! Your umbrella was in my shop again. What next, you forget your head?", notes="Shaking out her umbrella. Scolding, fond.")
L(P, "zhen", "Thanks, Auntie Hui. You're closing late tonight.")
L(P, "ah_hui", "Sirens all night. Who can sleep? Two tea eggs and the newspaper.")
L(P, "zhen", "The paper's yesterday's.")
L(P, "ah_hui", "Yesterday's news is still news, 小子.", sub="Yesterday's news is still news, kid.")
L(P, "porter", "Help me. Please. Lock the doors. Lock the doors!", notes="Staggering in, scrubs, bleeding from the arm.")
L(P, "zhen", "Sir? Sir, you're bleeding. Sit down, I'll call an ambulance.")
L(P, "porter", "No ambulance. They're coming out of the wards. They bit everyone. They bit everyone.")
L(P, "customer_ting", "What's wrong with him? His eyes are...")
L(P, "zhen", "Everybody behind the counter. Now.")
L(P, "ah_hui", "天啊！ What is he doing? 阿振！", sub="Oh my god! What is he doing? Zhen!", notes="Screaming.")
L(P, "zhen", "Back room! Mr. Wu, take Ting out the back door. Auntie, go!")
L(P, "customer_wu", "Come on, kid. Move!")
L(P, "zhen", "The shutter. Come on, come on, come on!")
L(P, "zhen", "啊！ 靠！ It bit me!", sub="Argh! Damn! It bit me!", notes="Pain and shock.")
L(P, "zhen", "Stay down. Stay down!")
L(P, "zhen", "Okay. Okay. It's just a scratch. It's just a scratch.", notes="Breathing hard, alone, the shutter down.")

scene("a1_fever", "Act 1: the fever, in Zhen's flat; the injection; the dream of Grandpa in Tainan", "WP-071")
P = "a1_fever"
L(P, "zhen", "Ninety-nine percent battery. Zero bars. Great.")
L(P, "dr_lin_room", "Open the door. I saw you on the stairs. I know you're bitten.", notes="Through the door, quiet and urgent.")
L(P, "zhen", "Who are you? Go away. I'm fine.")
L(P, "dr_lin_room", "You're not fine. In four hours you won't be you. I can stop it. Open the door.")
L(P, "zhen", "Show me your hands first.")
L(P, "dr_lin_room", "My name is Lin Yu-ting. I'm a doctor. I made what's in your blood, so listen carefully.")
L(P, "dr_lin_room", "This is PB-7S. It holds the infection back. It doesn't cure it. Roll up your sleeve.")
L(P, "zhen", "You made what, exactly?")
L(P, "dr_lin_room", "Later. This will burn, and then you'll have a fever. Don't fight the dreams.")
L(P, "zhen", "Dreams? What dreams? Ah! That burns!")
L(P, "grandpa", "阿振，閣咧睏？日頭曝尻川囉！", tts="阿振，還在睡？太陽曬屁股了！", lang="nan",
  sub="Zhen, still asleep? The sun's shining on your backside!", notes="Taiwanese. The placeholder reads a Mandarin version; needs a Hokkien speaker.")
L(P, "zhen", "阿公？ Grandpa? This is the house in Tainan.", sub="Grandpa? Grandpa? This is the house in Tainan.", notes="Dreamy, disbelieving.")
L(P, "grandpa", "人若欺負你，你就提這跤拖仔。", tts="如果有人欺負你，你就拿這隻拖鞋。", lang="nan",
  sub="If anyone picks on you, you take this slipper.", notes="Taiwanese. Holding up the blue slipper, mock-stern.")
L(P, "grandpa", "拖仔飛出去，閻羅王嘛著驚！", tts="拖鞋飛出去，閻羅王也會怕！", lang="nan",
  sub="When this slipper flies, even the King of Hell runs!", notes="Taiwanese. Laughing.")
L(P, "zhen", "Grandpa, I'm scared.")
L(P, "grandpa", "驚啥？你是阮孫。去，起來。", tts="怕什麼？你是我的孫子。去，起來。", lang="nan",
  sub="Scared of what? You're my grandson. Go on. Get up.", notes="Taiwanese. Gentle.")
L(P, "dr_lin_room", "Your fever broke. Good. You're still you.")
L(P, "dr_lin_room", "Keep the doses cold. One every few days, or the fever comes back. And next time it won't leave.")
L(P, "zhen", "How many are there?")
L(P, "dr_lin_room", "Three here. The rest are in my office. Thirty-third floor of Taipei 101.")
L(P, "zhen", "Of course they are.")

scene("a1_morning", "Act 1: morning in Xinyi South; Uncle Kao in the lobby", "WP-071")
P = "a1_morning"
L(P, "zhen", "The garbage truck still comes. The world ends, and the garbage truck still plays Für Elise.",
  tts="The garbage truck still comes. The world ends, and the garbage truck still plays fur a lease.", notes="Für Elise said the English way.")
L(P, "uncle_kao", "Halt! Who goes there? Identify yourself!")
L(P, "zhen", "Uncle Kao, it's me. Zhen. Fourth floor.")
L(P, "uncle_kao", "Su from the fourth floor. You look terrible. Were you drinking?")
L(P, "zhen", "Something like that. Why are you sitting in the lobby with a stool?")
L(P, "uncle_kao", "Thirty years I guard this building. Thirty years! You think some sick people make me leave my post?")
L(P, "uncle_kao", "In the army, we held a bridge for three days with one rifle and a pot of rice. This is nothing.")
L(P, "zhen", "I'm going to make my flat safe. You should come upstairs.")
L(P, "uncle_kao", "My post is here. You bring me tea sometimes. Then we are even.")

scene("a1_kao_pills", "Act 1: Uncle Kao asks for painkillers for Ah-Hui (replaces survivor_intro)", "WP-071")
P = "a1_kao_pills"
L(P, "uncle_kao", "Su. Ah-Hui's back is bad again. She won't say it. Too proud, that one.", node="start")
L(P, "uncle_kao", "Two packs of painkillers. The pharmacy on Lane B, if those people haven't eaten the pharmacist.", node="need")
L(P, "zhen", "I'll look.", node="look")
L(P, "uncle_kao", "Good boy. Your grandpa raised you right.", node="give")
L(P, "uncle_kao", "Here. My service knife. Older than you, and still sharp. Don't lose it.", node="after")
L(P, "uncle_kao", "I'm right behind you. Don't walk so fast, my knees are seventy-one.", node="follow")
L(P, "uncle_kao", "I hold here. Nobody passes.", node="wait")

scene("a1_supply", "Act 1: the Supply Run; Ah-Hui joins", "WP-071")
P = "a1_supply"
L(P, "zhen", "Water, rice, a first aid kit. A normal shopping list. With those things outside.")
L(P, "ah_hui", "阿振！ You're alive! I thought those people got you at the store.", sub="Zhen! You're alive! I thought those people got you at the store.")
L(P, "zhen", "They tried. Auntie, come to my building. Uncle Kao's holding the lobby.")
L(P, "ah_hui", "That old soldier? He can't hold a teacup. Fine. But I'm bringing my wok.")
L(P, "ah_hui", "Look at this kitchen. Instant noodles, beer, one egg. 夭壽喔！", sub="Look at this kitchen. Instant noodles, beer, one egg. Unbelievable!")
L(P, "ah_hui", "From today, this is a breakfast shop. Nobody fights on an empty stomach.")
L(P, "zhen", "Yes, Auntie.")
L(P, "ah_hui", "吃飽了沒？ No? Sit. Eat first, then go fight your monsters.", sub="Have you eaten? No? Sit. Eat first, then go fight your monsters.", notes="Her greeting every morning at the safehouse.")

scene("a1_rage", "Act 1: infected break into the building; Uncle Kao and the red stool (Uncle Rage)", "WP-071")
P = "a1_rage"
L(P, "uncle_kao", "They're in the stairwell! Su! Get behind me!")
L(P, "uncle_kao", "來啊！來啊！ You want my building? Come and take it!", sub="Come on! Come on! You want my building? Come and take it!", notes="Roaring, swinging the stool.")
L(P, "zhen", "Uncle, you're going to get yourself killed!")
L(P, "uncle_kao", "Thirty years! Nobody passes!")
L(P, "uncle_kao", "Hah. Hah. You see? Nobody passes.", notes="Out of breath, triumphant.")
L(P, "zhen", "You just beat three of them with a plastic stool.")
L(P, "uncle_kao", "Red stool. Very strong. Every shop in Taiwan has one. Every uncle knows how to use it.")
L(P, "uncle_kao", "You hold it here, by the legs. Not too tight. You are angry, but your hands stay loose. Like this. 啪！", sub="You hold it here, by the legs. Not too tight. You are angry, but your hands stay loose. Like this. Pow!")
L(P, "zhen", "My arm is buzzing. Like the fever.")
L(P, "uncle_kao", "That is the anger. Good. Now use it.")

scene("a1_tower", "Act 1: Taipei 101: the lobby note, the generator, 33F (Dr. Lin by phone)", "WP-071")
P = "a1_tower"
L(P, "dr_lin", "Start in the lobby. Look for anything from security. They always leave themselves a way out.")
L(P, "zhen", "A note from a guard. Radio on eighty-nine. Generator in B2. Signed, Old Lu.")
L(P, "zhen", "Old Lu. Uncle Kao's friend. He made it this far.")
L(P, "zhen", "Generator's running. Lights, lifts. And every one of them heard that.")
L(P, "dr_lin", "Thirty-third floor. Penglai's offices. My notes are in the lab behind reception. The doses are in the cold room.")
L(P, "zhen", "Penglai Biomedical. Healing Taiwan, one life at a time. Nice slogan.")
L(P, "zhen", "A payment. Ten million to a family in Nangang, for their understanding. Fourteen months ago.", notes="Evidence 1.")
L(P, "dr_lin", "That was the first one. A technician. They told us it was a psychotic break.")
L(P, "zhen", "You knew.")
L(P, "dr_lin", "I knew enough. Not enough. Take the doses, Zhen. You can hate me later.")

scene("a1_radio89", "Act 1: the emergency radio on 89F; DJ Lulu answers", "WP-071")
P = "a1_radio89"
L(P, "zhen", "Hello? Anyone? This is Taipei 101, eighty-ninth floor. Is anyone listening?")
L(P, "dj_lulu", "Well, hello, Taipei 101! You're live on Midnight Taipei, honey. I'm Lulu. Who's calling?")
L(P, "zhen", "My name's Zhen. There are three of us in Xinyi South. Is anyone else out there?")
L(P, "dj_lulu", "More than you'd think. Fewer than I'd like. Stay on this frequency, Zhen. I'll keep the lights on if you keep breathing.")
L(P, "dj_lulu", "And to everyone else out there: you heard him. Xinyi's still got a pulse.")

scene("a1_raid", "Act 1 ends: Penglai Security comes for Dr. Lin; the fight in the lanes", "WP-071")
P = "a1_raid"
L(P, "commander_ko", "Residents of Xinyi South. This is Penglai Security. We are looking for Doctor Lin Yu-ting.")
L(P, "commander_ko", "Hand her over, and nobody gets hurt. You have ten minutes.")
L(P, "dr_lin_room", "They're here for me. Zhen, give me to them. It's the only way they'll leave you alone.")
L(P, "zhen", "Not happening. Auntie, Uncle, the back stairs.")
L(P, "ah_hui", "Penglai? The medicine company? 那些人...... They did this?", sub="Penglai? The medicine company? Those people... They did this?")
L(P, "commander_ko", "Time's up. Teams one and two, go.")
L(P, "uncle_kao", "I'm staying. This is my building.")
L(P, "zhen", "Uncle, no.")
L(P, "uncle_kao", "Go! Take the doctor. Thirty years, nobody passes. Go!")
L(P, "dr_lin_room", "Where are we going?")
L(P, "zhen", "Anywhere they're not.")

# ---------------------------------------------------------------- Act 2
scene("a2_studio", "Act 2: DJ Lulu's studio in Daan, through the MRT tunnels", "WP-076")
P = "a2_studio"
L(P, "dj_lulu_room", "Well, look who crawled out of the MRT. Welcome to Midnight Taipei, Zhen. Mind the cables.")
L(P, "zhen", "You run all this by yourself?")
L(P, "dj_lulu_room", "Me, a generator, two thousand records, and a cat who hates everyone. We're doing great.")
L(P, "dj_lulu_room", "People call in. They tell me where the water is, and where the bad places are. I tell everybody else. That's the job now.")
L(P, "dj_lulu_room", "And here's one for you. There are ships at Keelung. The coast guard is taking people. Nobody knows how many.")
L(P, "zhen", "Keelung. That's the other side of the basin.")
L(P, "dj_lulu_room", "Then you'd better start walking, honey.")

scene("a2_market", "Act 2: the night market; Maya; Tapioca Vortex", "WP-073")
P = "a2_market"
L(P, "maya", "Keep pressure on it. Both hands. Good. You're doing fine.")
L(P, "zhen", "You're a nurse?")
L(P, "maya", "A caregiver. Before that, a nurse, in Manila. Now? Whatever this is.")
L(P, "maya", "My employer, Mrs. Hsu, turned on the first day. I was holding her hand.")
L(P, "zhen", "I'm sorry.")
L(P, "maya", "Don't be sorry. Be useful. They come at night, when the lights go on. Will you stay and help?")
L(P, "maya", "My daughter is in Manila. She is nine. If your way out has a seat, I want it.")
L(P, "zhen", "Then we're going the same way.")
L(P, "ah_hui", "Milk tea, half sugar, less ice. Even at the end of the world, we have standards.")
L(P, "ah_hui", "You shake it like this. Up, down, round and round. The pearls go everywhere. 小心！", sub="You shake it like this. Up, down, round and round. The pearls go everywhere. Careful!")
L(P, "zhen", "The pearls are spinning. Auntie, step back!")

scene("a2_hospital", "Act 2: Xinyi General Hospital; Jun; evidence 2", "WP-074")
P = "a2_hospital"
L(P, "zhen", "Xinyi General. Where it started.")
L(P, "dr_lin", "The trial ward is on the eighth floor. The records room is next to the nurses' station. Be careful. Those patients were my patients.")
L(P, "ah_hui", "Jun works here. Radiology. 阿俊...... He always forgets to call his mother.", sub="Jun works here. Radiology. Jun... He always forgets to call his mother.")
L(P, "jun", "Ma? Ma, is that you?", notes="If the player is fast enough: alive, hiding in radiology.")
L(P, "ah_hui", "阿俊！ You stupid boy, you never call!", sub="Jun! You stupid boy, you never call!", notes="Crying and laughing.")
L(P, "jun", "The phones are down, Ma. I'm sorry. I'm sorry.")
L(P, "zhen", "Auntie. I'm sorry. It's his badge.", notes="If the player is too late.")
L(P, "ah_hui", "Give it to me. Give me his badge.", notes="Quiet. No tears yet.")
L(P, "zhen", "A report from a care home in Wanhua. A patient attacked a nurse. Do not file. Five months ago.", notes="Evidence 2.")
L(P, "dr_lin", "I never saw that report. I swear to you.")
L(P, "zhen", "And they kept the trial going anyway.")

scene("a2_lab", "Act 2: the Nangang lab; evidence 3; Victor Tsai's recording; the cure", "WP-076")
P = "a2_lab"
L(P, "zhen", "Penglai's lab. Guards on every door.")
L(P, "zhen", "The trial schedule. Signed off after both incidents. They knew, and they went ahead.", notes="Evidence 3.")
L(P, "victor_tsai", "To all Penglai staff. What happened today is a tragedy. It is not our fault.", notes="A recording on a lab terminal.")
L(P, "victor_tsai", "PB-7 is the future of medicine. Nothing that happens in this city changes that. Secure the samples. Secure the data. Then secure yourselves.")
L(P, "victor_tsai", "And find Doctor Lin. She is not well. She may say things that hurt us all.")
L(P, "dr_lin", "PB-7C. The cure. It's real, Zhen. But it needs the bioreactor, my missing work, and your blood. Stabilised blood.")
L(P, "zhen", "So I'm the cure now.")
L(P, "dr_lin", "You're the only person alive who might be.")

scene("a2_lin_choice", "Act 2: Penglai's offer: Dr. Lin for the safehouse (the act's key choice)", "WP-076")
P = "a2_lin_choice"
L(P, "commander_ko", "Mr. Su. Commander Ko. You have something of ours.", tts="Mister Sue. Commander Ko. You have something of ours.")
L(P, "commander_ko", "Give us Doctor Lin, and we forget your safehouse exists. Your auntie, your old man. Everyone sleeps easy.")
L(P, "dr_lin_room", "Do it, Zhen. I've earned it.")
L(P, "zhen", "She stays with us. Come and get her.", node="protect")
L(P, "zhen", "Lulu knows someone in the coast guard. You're going to tell them everything, Doctor.", node="witness")
L(P, "zhen", "Where do you want her?", node="give_up", notes="Flat. Hating himself.")
L(P, "dr_lin_room", "Thank you. I don't deserve it.", node="protect_reply")
L(P, "dr_lin_room", "A witness. Yes. That's something I can still be.", node="witness_reply")
L(P, "dr_lin_room", "It's alright. It's alright, Zhen.", node="give_up_reply")

scene("a2_bridges", "Act 2 ends: the bridges close; crossing into New Taipei", "WP-076")
P = "a2_bridges"
L(P, "dj_lulu", "Midnight Taipei, with bad news, as usual. The bridges are closing. If you're crossing the river, cross tonight.")
L(P, "dj_lulu", "And the coast guard says the last ships leave Keelung in about two weeks. Two weeks, Taipei. Start walking.")
L(P, "zhen", "Pack what you can carry. We cross tonight.")
L(P, "uncle_kao", "Thirty years is enough. Somebody has to keep you children alive.", notes="Only if Zhen persuaded him to leave the building.")

# ---------------------------------------------------------------- Act 3
scene("a3_temple", "Act 3: the Temple Watch in New Taipei; Master Wang; Amy Lo; Beehive Blast", "WP-078")
P = "a3_temple"
L(P, "master_wang", "Stop there. This is the Temple Watch. Show us your arms. Both of them.")
L(P, "zhen", "We're not sick. We need somewhere to sleep, and medicine.")
L(P, "master_wang", "Everybody needs medicine. Not everybody respects the gods. Light some incense. Then we talk.")
L(P, "master_wang", "The fireworks were for the festival. Tonight we light them anyway. The gods like noise, and so do the dead.")
L(P, "master_wang", "Watch how the rack fires. Like bees from a hive. Stand close and you will feel it.")
L(P, "master_wang", "年輕人，神明有在看。 Don't make me regret this.", sub="Young man, the gods are watching. Don't make me regret this.")
L(P, "amy_lo", "You're the one from the radio. Zhen, right? Amy Lo. I fly cargo planes. Flew.")
L(P, "amy_lo", "There's a light aircraft at Songshan. Four seats. If someone fixes it and clears a runway, I can get it off the ground.")
L(P, "zhen", "Only four seats?")
L(P, "amy_lo", "Four seats. I never said it was a good plan.")

scene("a3_industrial", "Act 3: the industrial zones: fuel, parts, a vehicle", "WP-079")
P = "a3_industrial"
L(P, "zhen", "Fuel, engine parts, a truck that starts. The shopping list, New Taipei edition.")
L(P, "maya", "Smell that? Diesel. There's a tank somewhere close.")
L(P, "zhen", "Forklift keys. Somebody left in a hurry.")

scene("a3_tamsui", "Act 3: Tamsui; Captain Chen and the Golden Harvest", "WP-079")
P = "a3_tamsui"
L(P, "captain_chen", "Hey! You! You know engines? No? Then you know nothing. Hand me that wrench.")
L(P, "captain_chen", "The Golden Harvest. Thirty years at sea, never sank once. Now she sits on the sand like a fat cat.")
L(P, "captain_chen", "My crew. All gone. Turned. I couldn't even give them a burial at sea.", notes="The bluster drops.")
L(P, "captain_chen", "You find me diesel and a fuel pump, and I take you anywhere the sea goes. Japan, even. 我發誓。", sub="You find me diesel and a fuel pump, and I take you anywhere the sea goes. Japan, even. I swear.")
L(P, "captain_chen", "La la la, the harbour lights are calling. The Golden Harvest is coming home.", notes="Singing badly, an original sea song.")

scene("a3_road", "Act 3: the expressway and the tunnel to Keelung", "WP-079")
P = "a3_road"
L(P, "zhen", "The expressway. Every car in Taipei tried to leave on the same day.")
L(P, "amy_lo", "The tunnel's dark. Something is moving in there.")
L(P, "zhen", "Keelung. Lit up like a fortress.")

scene("a3_keelung", "Act 3: Keelung: the Port Authority, the Harbour Crew, Victor Tsai", "WP-081")
P = "a3_keelung"
L(P, "colonel_ho", "Halt. Port Authority. Everyone goes through the check. The infected do not board. No exceptions.")
L(P, "colonel_ho", "Places on the ship are limited. Medics, engineers, families with children first. Everyone else waits.")
L(P, "boss_fei", "You want the Orient Star? Everybody wants the Orient Star. Fuel, medicine, gold. Or those little doses I hear about.")
L(P, "boss_fei", "I don't care who you are. I care what you pay.")
L(P, "victor_room", "Mr. Su. At last. You've been very hard to find.", tts="Mister Sue. At last. You've been very hard to find.")
L(P, "victor_room", "You and I want the same thing. To leave. I can make that easy. A cabin, papers, a hot meal. All I need is a little of your blood.")
L(P, "zhen", "You killed this city.")
L(P, "victor_room", "I tried to save it. The city didn't cooperate.")

scene("a3_lastship", "Act 3 ends: the last ship announced; every route in sight", "WP-082")
P = "a3_lastship"
L(P, "colonel_ho_pa", "Attention. The last evacuation ship sails in seven days. Places are limited. Checks are strict.")
L(P, "boss_fei", "The price just went up. Supply and demand, kid.")
L(P, "captain_chen", "One more part. The fuel pump. Then she floats.")
L(P, "amy_lo", "I need a runway, Zhen. Two thousand metres with nothing on it. Easy, right?")

# ---------------------------------------------------------------- Act 4
scene("a4_last_night", "Act 4: the last night; Commander Ko, then Victor", "WP-088")
P = "a4_last_night"
L(P, "zhen", "This is it. One way out. Let's make it count.")
L(P, "ko_room", "Su Zhen-wen. You've had a good run. Mr. Tsai would like his property back.", tts="Sue Zhen-wen. You've had a good run. Mister Tsai would like his property back.")
L(P, "zhen", "I'm not anyone's property.")
L(P, "ko_room", "Everyone is someone's property, in the end. Teams, take him alive.")
L(P, "ko_room", "You're stronger than the reports said.", notes="Defeated.")
L(P, "victor_room", "Enough. Mr. Su, one last offer. Your blood for a guaranteed cabin. You, and one person of your choice.", tts="Enough. Mister Sue, one last offer. Your blood for a guaranteed cabin. You, and one person of your choice.")
L(P, "victor_room", "A sensible man. I always liked sensible men.", node="deal", notes="If Zhen takes the deal.")
L(P, "victor_room", "You can't do this. Do you know who I am?", node="arrest")
L(P, "colonel_ho", "Victor Tsai, you are under arrest. The evidence travels with you.", node="arrest_ho")
L(P, "victor_room", "No. No, wait! Su! Su!", node="left", tts="No. No, wait! Sue! Sue!", notes="Left to the infected.")

scene("a4_final_choice", "Act 4: one place too few; volunteers", "WP-089")
P = "a4_final_choice"
L(P, "zhen", "There's one place too few.")
L(P, "uncle_kao", "Su. I stay. Somebody has to guard the building until you come back.", node="kao")
L(P, "captain_chen", "I have had my years at sea. Give my place to someone with more years left.", node="chen")
L(P, "dr_lin_room", "Let me stay. It's my mess. I should be here when it's cleaned up.", node="lin")
L(P, "zhen", "Thank you. I'll come back. I promise.", node="accept")
L(P, "zhen", "No. We all go, or we find another way.", node="refuse")

scene("a4_endings", "Act 4: endings (section 9 of the bible)", "WP-089")
P = "a4_endings"
L(P, "dj_lulu", "This is Midnight Taipei, and tonight I'm reading you something different. These are Penglai Biomedical's own papers.", node="evidence_1")
L(P, "dj_lulu", "They knew. Twice. And they kept going. Remember that, Taiwan. Remember who paid.", node="evidence_2")
L(P, "colonel_ho_pa", "All passengers aboard. Cast off.", node="ship")
L(P, "captain_chen", "Hey-yah! The Golden Harvest is going home!", tts="Hey yah! The Golden Harvest is going home!", node="boat")
L(P, "amy_lo", "Rotate. Look down, Zhen. Say goodbye to the tower.", node="plane")
L(P, "zhen", "媽，是我。 I'm okay. I'm staying a little longer. I'll call you. I promise.", node="stay",
  sub="Mom, it's me. I'm okay. I'm staying a little longer. I'll call you. I promise.", notes="His reply to his mother's last message (Stay, good).")

# ---------------------------------------------------------------- phones and radio
scene("phone_mum", "Zhen's mother's voice messages (arrive when the network flickers)", "WP-070")
P = "phone_mum"
L(P, "mother", "振文，是媽媽。 I saw the news. Call me back. Please.", sub="Zhen-wen, it's Mom. I saw the news. Call me back. Please.")
L(P, "mother", "The airlines say there are no flights. I'm calling everyone I know. Get off the island. Get to Japan, and I'll get you here.")
L(P, "mother", "I know we haven't talked. I know that's my fault. Just answer once. Just once.")
L(P, "mother", "They say the ships leave from Keelung. Are you going? Don't wait for anyone. Please don't wait.")
L(P, "mother", "I keep your room ready. It's silly. You've never even seen it.")
L(P, "mother", "Your grandpa would be so angry with me. He'd throw his slipper at me. I deserve it.")

scene("phone_victor", "Victor Tsai's calls", "WP-070")
P = "phone_victor"
L(P, "victor_tsai", "Mr. Su. You don't know me, but you have something that belongs to my company.", tts="Mister Sue. You don't know me, but you have something that belongs to my company.")
L(P, "victor_tsai", "Doctor Lin is a brilliant woman, and a sick one. Whatever she told you, she believes it. That's the tragedy.")
L(P, "victor_tsai", "Everyone has a price, Mr. Su. I'm a patient man. I'll wait to hear yours.", tts="Everyone has a price, Mister Sue. I'm a patient man. I'll wait to hear yours.")

scene("phone_lin", "Dr. Lin's calls between missions", "WP-070")
P = "phone_lin"
L(P, "dr_lin", "How's the fever? Be honest. If your hands are shaking, take a dose now, not later.")
L(P, "dr_lin", "You're past the safe point. I need you to take a dose. Please, Zhen.")
L(P, "dr_lin", "I didn't do this to make money. I did it because my father's heart gave out at fifty. I wanted to fix hearts. That's all.")

scene("radio", "Midnight Taipei broadcasts (the radio, through the game)", "WP-094")
P = "radio"
L(P, "dj_lulu", "Good evening, Taipei. This is Midnight Taipei, coming to you on a generator and a lot of instant coffee. If you can hear this, you're doing better than most.")
L(P, "dj_lulu", "Survivor message: Grandma Lin in Songshan says her grandson Hao should come home. The door's unlocked, and there's rice.")
L(P, "dj_lulu", "Public service announcement. They don't like bright lights, and they love loud noises. So no karaoke, Taipei. I know. I know.")
L(P, "dj_lulu", "Water report: the fountain in the park on Civic Boulevard still runs. Boil it. Seriously, honey, boil it.")
L(P, "dj_lulu", "The rumour mill says the army's coming. The rumour mill also says the army's gone. I'll believe it when they call in.")
L(P, "dj_lulu", "This next song goes out to everyone sleeping in a convenience store tonight. You know who you are.")
L(P, "dj_lulu", "Keelung update: the coast guard is checking everybody for bites. Don't lie to them, honey. They can tell.")
L(P, "dj_lulu", "Week two, Taipei. Still here. Still spinning records. Still waiting for your calls.")
L(P, "dj_lulu", "If you can hear me in New Taipei: the Temple Watch has medicine and fireworks, and they're grumpy about both. Bring incense.")
L(P, "dj_lulu", "That's Midnight Taipei for tonight. Lock your doors, count your people, and say their names out loud. Goodnight.")

# ---------------------------------------------------------------- barks
scene("bark_zhen", "Zhen in play: combat, survival, finds", "WP-092")
P = "bark_zhen"
for nid, t, *rest in [
    ("spot_1", "Here they come."), ("spot_2", "There's one by the car."), ("spot_3", "Easy. Easy. Don't see me."),
    ("spot_4", "Too many. Back off, back off."), ("spot_5", "靠，又一個。", "Damn, another one."),
    ("hit_1", "Stay down!"), ("kill_1", "Got him."), ("kill_2", "That's for the store."), ("kill_3", "Sorry. Sorry."),
    ("hurt_1", "Ah!"), ("hurt_2", "That's going to bruise."), ("low_health", "I need to patch this up. Now."),
    ("reload", "Come on, load, load!"), ("no_ammo", "Out of ammo. Great."),
    ("infection_up", "The fever's coming back."), ("infection_high", "Need a dose. Soon. Not now. Not now."),
    ("dose", "Okay. Okay. That's better."), ("tired", "So tired. Just five minutes."),
    ("hungry", "I'm starving. Even an expired rice ball sounds good."), ("thirsty", "I need water."),
    ("locked", "It's locked."), ("stuck", "This one's stuck."), ("empty", "Nothing useful."), ("jackpot", "Look at all this. Jackpot."),
    ("heavy", "Too heavy. Something has to go."), ("batteries", "Batteries. Nice."),
    ("listen", "Quiet. Listen."), ("door", "Was that a door?"), ("rain", "Rain's getting heavier."),
    ("power", "The lights are on. Somebody's got power."), ("safehouse", "Home. Sort of."),
    ("slipper", "阿公，幫幫我！", "Grandpa, help me!"), ("stool", "Uncle, lend me your anger!"),
    ("vortex", "Half sugar, less ice!"), ("beehive", "Light it up!"), ("death", "No...")]:
    sub = rest[0] if rest else ""
    L(P, "zhen", t, sub=sub, node=nid)

scene("bark_companions", "Companions in play and at the safehouse", "WP-054")
P = "bark_companions"
for nid, ch, t, *rest in [
    ("hui_morning", "ah_hui", "早安！ Breakfast is ready. Eat before it gets cold.", "Good morning! Breakfast is ready. Eat before it gets cold."),
    ("hui_hurt", "ah_hui", "Aiyo, look at you. Sit. Sit! Let me see."),
    ("hui_scold", "ah_hui", "You call that rice? That's not rice, that's sand."),
    ("hui_danger", "ah_hui", "阿振，後面！", "Zhen, behind you!"),
    ("hui_night", "ah_hui", "Lock the door. Twice. I'm counting."),
    ("kao_guard", "uncle_kao", "Quiet night. Too quiet. In the army we'd say that means trouble."),
    ("kao_story", "uncle_kao", "Did I ever tell you about the bridge? Three days. One rifle."),
    ("kao_danger", "uncle_kao", "Contact! Front door! Nobody passes!"),
    ("kao_tired", "uncle_kao", "My knees are older than this building. Give me a minute."),
    ("maya_heal", "maya", "Hold still. This will sting."),
    ("maya_danger", "maya", "Zhen, on your left!"),
    ("maya_night", "maya", "I'll take first watch. I don't sleep much anyway."),
    ("maya_daughter", "maya", "She'd be in school now. Grade four. She likes maths, can you believe it?"),
    ("chen_sea", "captain_chen", "Wind from the north. Good sailing tomorrow, if we had a boat."),
    ("chen_danger", "captain_chen", "Ha! Come on then, you ugly fish!"),
    ("lin_dose", "dr_lin_room", "Let me check your eyes. Look at the light. Good."),
    ("lin_guilt", "dr_lin_room", "Every one of them was a patient once. I try to remember that.")]:
    sub = rest[0] if rest else ""
    L(P, ch, t, sub=sub, node=nid)

scene("bark_penglai", "Penglai Security soldiers in combat", "WP-081")
P = "bark_penglai"
for nid, t in [("spot", "Target sighted! Over there!"), ("move", "Move, move!"), ("warn", "He's infected. Watch his hands!"),
               ("down", "We have a man down!"), ("reload", "Reloading!"), ("alive", "Take him alive! Commander's orders!"),
               ("search", "Spread out. He's here somewhere."), ("retreat", "Fall back! Fall back!")]:
    L(P, "penglai_soldier", t, node=nid)

g.write_csv(g.LINES_CSV, rows, F)
chars = {}
for r in rows:
    chars[r["character"]] = chars.get(r["character"], 0) + 1
print(len(rows), "lines;", sorted(chars.items(), key=lambda kv: -kv[1]))
