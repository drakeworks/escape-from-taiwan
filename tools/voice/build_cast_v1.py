# Kept for the record: the one-off builder of voice_cast.csv and voice_pronunciations.csv v1 (WP-143). Edit the CSVs directly now.
import sys; sys.path.insert(0, "/home/claude/cogito-framework/tools/voice")
import generate_voice as g
F = ["character","name","voice","speed","pitch","filter","notes"]
rows = [
 ("zhen","Su Zhen-wen (Zhen), 26","v11_65","1.0","0","none","The player. English; Mandarin slips in when scared, angry or with elders (bible 4)."),
 ("ah_hui","Ah-Hui (阿惠), 58","v11_13","1.08","0","none","Breakfast-shop auntie. Fierce, practical, scolds out of love."),
 ("uncle_kao","Uncle Kao (高伯), 71","v11_68","0.9","0","none","Retired security guard. Boasts about the army; proud, stubborn, kind."),
 ("survivor","Survivor (current game; becomes Uncle Kao in WP-071)","v11_68","0.9","0","none","survivor_intro.tres"),
 ("dr_lin","Dr. Lin Yu-ting (林玉婷), 45","v11_33","1.05","0","phone","PB-7's lead researcher. Guilty, sharp, always short on time. Mostly by phone."),
 ("dr_lin_room","Dr. Lin in person","v11_33","1.05","0","none","Same voice as dr_lin, without the phone filter."),
 ("dj_lulu","DJ Lulu (露露)","v11_50","1.08","0","radio","Host of Midnight Taipei. Warm, wry, calls everyone honey."),
 ("dj_lulu_room","DJ Lulu in person","v11_50","1.08","0","none","Same voice as dj_lulu, in her studio."),
 ("mother","Zhen's mother (Los Angeles)","v11_25","0.95","0","phone","Voice messages. Guilty, loving, a little formal."),
 ("victor_tsai","Victor Tsai (蔡維德), 55","v11_83","0.95","0","phone","Penglai's CEO. Charming in public, cold in private. Calls and recordings."),
 ("victor_room","Victor Tsai in person","v11_83","0.95","0","none","Same voice as victor_tsai, in person (Act 3-4)."),
 ("commander_ko","Commander Ko (柯隊長)","v11_67","1.0","0","loudhailer","Penglai Security. Clipped and professional."),
 ("ko_room","Commander Ko in person","v11_67","1.0","0","none","Same voice as commander_ko, face to face."),
 ("penglai_soldier","Penglai Security soldier","v11_86","1.1","0","none","Combat barks."),
 ("maya","Maya Santos, 34","af_aoede","1.0","0","none","Filipina caregiver and nurse. Calm, direct."),
 ("captain_chen","Captain Chen (陳船長), 62","v11_71","0.95","-1","none","Fishing-boat captain. Loud, sings, grieving his crew."),
 ("amy_lo","Amy Lo (羅艾美), 31","v11_5","1.05","0","none","Cargo-airline first officer. Dry humour."),
 ("master_wang","Master Wang (王師父)","v11_84","0.9","0","none","Temple Watch leader. Generous, suspicious, devout."),
 ("colonel_ho","Colonel Ho (何上校)","v11_60","0.97","0","none","Keelung Port Authority. Fair but ruthless."),
 ("colonel_ho_pa","Colonel Ho on the harbour speakers","v11_60","0.97","0","pa","Same voice as colonel_ho, public address."),
 ("boss_fei","Boss Fei (飛哥)","v11_88","1.05","0","none","Harbour Crew boss. Business only."),
 ("grandpa","Grandpa (阿公), in the fever dream","v11_101","0.88","-1","dream","Zhen's grandfather in Tainan. Speaks Taiwanese (placeholder reads Mandarin)."),
 ("porter","Hospital porter","v11_69","0.9","0","none","Bitten, terrified, dying."),
 ("customer_wu","Mr. Wu, a regular","v11_59","1.0","0","none","Office worker, night-shift regular at the FamiWay."),
 ("customer_ting","Ting, a student","v11_40","1.08","0","none","University student buying instant noodles."),
 ("jun","Jun (阿俊), Ah-Hui's son","v11_96","1.0","0","none","Radiology tech at Xinyi General."),
 ("news_anchor","TV news anchor","v11_22","1.0","0","pa","Kiosk TV news, in Mandarin."),
 ("announcer","Emergency broadcast","bf_emma","1.0","0","pa","Kiosk and public-address announcements, in English."),
]
g.write_csv(g.CAST_CSV, [dict(zip(F, r)) for r in rows], F)
P = ["word","say_as_en","say_as_zh","notes"]
pr = [
 ("Zhen","Jen","振","Su Zhen-wen; Chinese voices say names in Chinese"),("Zhen-wen","Jen when","振文",""),
 ("Su","Sue","蘇",""),("Xinyi","Shin ye","信義",""),("Kao","Cow","高",""),("Ah-Hui","Ah way","阿惠",""),
 ("Hui","way","惠","Auntie Hui"),("Lulu","Loo loo","露露",""),("Yu-ting","You ting","玉婷",""),("Lin","Lin","林",""),
 ("Penglai","Pong lie","蓬萊",""),("Tsai","Chai","蔡",""),("Daan","Dah an","大安",""),("Keelung","Key lung","基隆",""),
 ("Tamsui","Dawn sway","淡水",""),("Songshan","Song shan","松山",""),("Nangang","Nan gang","南港",""),
 ("Wanhua","Wan wah","萬華",""),("Tainan","Tie nan","台南",""),("Wu","Woo","吳",""),("Ko","Co","柯",""),
 ("Ho","Ho","何",""),("Fei","Fay","飛哥","Boss Fei"),("Wang","Wong","王",""),("Hsu","Shoe","許",""),("Jun","June","阿俊",""),
 ("Ting","Ting","婷",""),("Hao","How","豪",""),("Chen","Chun","陳",""),("Lu","Lou","呂","Old Lu, the guard"),
 ("Lo","Low","羅",""),("FamiWay","Fam e way","Fam e way","the store chain (invented; not a real brand name)"),("7GO","Seven go","Seven go",""),
 ("101","one oh one","一零一","Taipei 101"),("PB-7","P B seven","P B seven",""),("PB-7S","P B seven S","P B seven S",""),
 ("PB-7C","P B seven C","P B seven C",""),("Okinawa","Okinawa","沖繩",""),("Manila","Manila","Manila",""),
 ("Taipei","Taipei","台北",""),("Shh","Shush","噓",""),("Für Elise","fur a lease","給愛麗絲","the garbage-truck tune"),("Taiwan","Taiwan","台灣",""),("Golden Harvest","Golden Harvest","金滿漁號",""),
]
g.write_csv(g.PRONOUNCE_CSV, [dict(zip(P, r)) for r in pr], P)
print(len(rows), "cast,", len(pr), "pronunciations")
