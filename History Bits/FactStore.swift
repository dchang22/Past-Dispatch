import Foundation
import Combine

@MainActor
final class FactStore: ObservableObject {
    @Published private(set) var facts: [Fact] = []

    func loadFacts() async {
        // 1) Try the app bundle (facts.json, all lowercase)
        if let url = Bundle.main.url(forResource: "facts", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Fact].self, from: data),
           !decoded.isEmpty {
            print("✅ Loaded \(decoded.count) facts from bundle facts.json")
            facts = decoded
            return
        }

        // 2) Fallback: try the embedded string (paste your JSON array below)
        if let embeddedData = Self.embeddedJSON.data(using: .utf8),
           let decoded2 = try? JSONDecoder().decode([Fact].self, from: embeddedData),
           !decoded2.isEmpty {
            print("✅ Loaded \(decoded2.count) facts from embedded JSON string")
            facts = decoded2
            return
        }

        // 3) Last resort: tiny seed so the app still runs
        print("⚠️ Falling back to 3-item seed (bundle and embedded JSON not found/invalid)")
        facts = Self.seed
    }

    // ===== Paste your JSON ARRAY between the triple quotes below =====
    // It must start with [ and end with ] (exactly your Facts.json content).
    // Example: Self.embeddedJSON = "[ { \"id\": \"001\", \"title\": \"...\", ... }, ... ]"
    static let embeddedJSON: String = """
    [
      {"title": "The bloodiest day in American history wasn’t at Gettysburg.",
        "body": "On September 17, 1862, near Sharpsburg, Maryland, Union and Confederate forces clashed at Antietam. In just twelve hours over 23,000 soldiers were killed, wounded, or missing, making it the bloodiest single day in U.S. history. The tactical draw gave Lincoln the opening to issue the preliminary Emancipation Proclamation. The preserved fields at Antietam remain a stark reminder of the Civil War’s human cost.",
        "tags": ["U.S. History","Civil War"]
      },
      { "title": "A single library fire erased centuries of human memory.",
        "body": "The Library of Alexandria drew scholars from across the Mediterranean and may have held hundreds of thousands of scrolls. Multiple fires over centuries—likely during Roman conflicts—destroyed much of its collection. The loss symbolizes how fragile knowledge can be when politics and war collide. It remains history’s most famous cautionary tale about preserving information.",
        "tags": ["Ancient History","Knowledge"]
      },
      { "title": "A volcano froze a Roman city in time.",
        "body": "In 79 CE, Mount Vesuvius buried Pompeii and Herculaneum under ash and pyroclastic flows. Thousands died within minutes, their final moments preserved in ash casts. Rediscovered in the 18th century, the cities revealed kitchens, graffiti, and paintings from everyday Roman life. Pompeii is a rare archaeological snapshot of an ordinary day turned catastrophe.",
        "tags": ["Ancient History","Archaeology"]
      },
      { "title": "The painting that changed how we look at war.",
        "body": "Picasso painted 'Guernica' in 1937 after the Nazi bombing of the Basque town during the Spanish Civil War. The enormous black-and-white canvas shows fractured bodies and screaming figures instead of traditional heroism. It traveled widely, rallying support against fascism and redefining political art. Today it remains a universal anti-war icon.",
        "tags": ["Art History","Politics"]
      },
      { "title": "An accident led Europe to the Americas.",
        "body": "In 1492 Columbus landed in the Bahamas believing he had reached Asia. His voyage opened centuries of transoceanic exchange—crops, animals, technology, and devastating diseases. It also began conquest and displacement that reshaped entire continents. The encounter permanently linked the Atlantic world.",
        "tags": ["World History","Exploration"]
      },
      { "title": "A teenager’s bullet lit the fuse of World War I.",
        "body": "On June 28, 1914, 19-year-old Gavrilo Princip assassinated Archduke Franz Ferdinand in Sarajevo. Alliance commitments turned a local crisis into a global war within weeks. The conflict shattered empires and set up the 20th century’s upheavals. A single trigger pulled the world into catastrophe.",
        "tags": ["World Wars","Politics"]
      },
      { "title": "When the sky turned radioactive over Ukraine.",
        "body": "In April 1986, a botched test at Chernobyl’s Reactor 4 caused an explosion and fire. Radiation spread across Europe, forcing mass evacuations and a permanent exclusion zone. The disaster exposed systemic secrecy and design flaws in the Soviet system. Pripyat’s empty apartments still stand as a warning from the nuclear age.",
        "tags": ["Modern History","Science"]
      },
      { "title": "The shortest war in history lasted under an hour.",
        "body": "In 1896, a succession dispute in Zanzibar escalated into British bombardment. The Sultan’s palace fell in about 38 minutes, ending the conflict almost as soon as it began. The episode shows how imperial power could decide sovereignty in a single morning. It’s a footnote with a long shadow.",
        "tags": ["World History","Colonialism"]
      },
      { "title": "73 seconds that changed spaceflight forever.",
        "body": "On January 28, 1986, Space Shuttle Challenger broke apart shortly after launch, killing all seven on board. Millions watched live, including classrooms following teacher-astronaut Christa McAuliffe. The tragedy grounded the shuttle program and reshaped NASA’s approach to risk. It also underlined how exploration always balances ambition and safety.",
        "tags": ["Modern History","Space"]
      },
      { "title": "The storming of a fortress set a revolution in motion.",
        "body": "On July 14, 1789, Parisians seized the Bastille, a royal fortress and prison with only seven inmates. The act became a symbol of revolt against tyranny and helped topple absolute monarchy in France. Bastille Day now celebrates the birth of civic liberty. A small prison became a massive idea.",
        "tags": ["European History","Revolution"]
      },
      {
        "title": "A future U.S. president once won a college football national championship.",
        "body": "In 1873, Woodrow Wilson served as head football coach at Princeton University, then known as the College of New Jersey. His team went undefeated and was later recognized as a national champion by retroactive selectors. Wilson later became president of Princeton, governor of New Jersey, and the 28th president of the United States. Few American leaders influenced both collegiate athletics and global diplomacy. His early career reflected the 19th-century belief that moral leadership extended beyond politics into education and sport.",
        "tags": ["U.S. History","Sports"]
      },
      {
        "title": "Cleopatra lived closer to the Moon landing than the pyramids.",
        "body": "Cleopatra VII ruled Egypt from 51 to 30 BCE during the final years of the Ptolemaic dynasty. The Great Pyramid of Giza was completed around 2560 BCE, more than 2,500 years earlier. Cleopatra lived closer in time to the Apollo 11 Moon landing in 1969 than to the construction of the pyramids. Even ancient rulers inherited civilizations already thousands of years old. Her reign occurred during a period when Egypt was deeply entangled with Roman politics and power struggles.",
        "tags": ["Ancient History","Time"]
      },
      {
        "title": "A pope once put a dead predecessor on trial.",
        "body": "In January 897 CE, Pope Stephen VI ordered the exhumation of Pope Formosus for a posthumous trial known as the Cadaver Synod. Formosus was accused of illegally holding multiple bishoprics and violating canon law. His corpse was dressed in papal robes, declared guilty, mutilated, and thrown into the Tiber River. The event reflected extreme political instability within the medieval papacy. Rival Roman factions used church authority as a weapon in their struggle for control.",
        "tags": ["Medieval History","Religion"]
      },
      {
        "title": "The ancient Olympic Games were banned by a Roman emperor.",
        "body": "The Olympic Games began in 776 BCE and were held every four years for over a millennium in Greece. In 393 CE, Emperor Theodosius I banned them as part of efforts to suppress pagan religious practices. The games disappeared until their revival in Athens in 1896. One decree erased a tradition older than Rome itself. The ban marked a broader transformation of the Roman world under Christian rule.",
        "tags": ["Ancient History","Sports"]
      },
      {
        "title": "Vikings established a confirmed settlement in North America.",
        "body": "Around 1000 CE, Norse explorers led by Leif Erikson founded a settlement at L’Anse aux Meadows in present-day Newfoundland. Archaeological remains, including longhouses and iron tools, confirm Viking presence. The site predates Columbus by nearly 500 years. European contact with the Americas began earlier than commonly taught. The settlement was likely a temporary base rather than a lasting colony.",
        "tags": ["Medieval History","Exploration"]
      },
      {
        "title": "A war between Italian cities began over a stolen bucket.",
        "body": "In 1325, tensions between Bologna and Modena escalated after Modenese soldiers stole a wooden bucket from a Bolognese well. The resulting Battle of Zappolino killed thousands despite the trivial cause. Modena won the conflict and still displays the bucket today. Symbolic insults could ignite real bloodshed in medieval Italy. City pride and rivalry often mattered more than the original offense.",
        "tags": ["Medieval History","War"]
      },
      {
        "title": "The first recorded labor strike occurred in ancient Egypt.",
        "body": "In 1152 BCE, tomb builders at Deir el-Medina stopped working after food rations were delayed. The workers organized sit-ins and demanded payment from royal officials. Their protest succeeded, and wages were restored. Labor rights were contested long before modern industry. The strike was recorded in official papyri, preserving workers’ voices across millennia.",
        "tags": ["Ancient History","Labor"]
      },
      {
        "title": "A Roman emperor planned to appoint his horse as consul.",
        "body": "The Roman historian Suetonius recorded that Emperor Caligula intended to name his horse, Incitatus, as a consul. The move was likely meant to humiliate the Senate rather than elevate the animal. Caligula’s reign was marked by erratic behavior and political intimidation. Power sometimes manifests through mockery rather than law. Ancient historians used such stories to illustrate moral decline and tyranny.",
        "tags": ["Ancient History","Politics"]
      },
      {
        "title": "The Berlin Wall fell because of a miscommunicated announcement.",
        "body": "On November 9, 1989, East German official Günter Schabowski mistakenly announced that travel restrictions were lifted immediately. Border guards, lacking clear instructions, opened checkpoints as crowds gathered. The wall effectively fell overnight without a formal plan. Bureaucratic confusion ended a Cold War symbol. The collapse accelerated the reunification of Germany within a year.",
        "tags": ["Modern History","Cold War"]
      },
      {
        "title": "The deadliest shipwreck in history was not the Titanic.",
        "body": "In January 1945, the German ship Wilhelm Gustloff was sunk by a Soviet submarine while evacuating civilians and soldiers. Over 9,000 people died, making it the deadliest maritime disaster on record. The tragedy occurred during the final months of World War II. War magnified loss far beyond peacetime disasters. The event received little attention due to the chaos of the collapsing Nazi regime.",
        "tags": ["World Wars","Maritime History"]
      },
      {
       "title": "Hadrian’s Wall marked the edge of the Roman world.",
       "body": "In 122 CE, Emperor Hadrian ordered the construction of a wall across northern Britain. Stretching about 73 miles, it marked the northern boundary of Roman control. The wall included forts, gates, and milecastles staffed by Roman soldiers. It symbolized defense, taxation, and imperial power rather than an impenetrable barrier. The structure reflected Rome’s shift from expansion to consolidation.",
       "tags": ["Ancient History","Roman Empire"]
     },
     {
       "title": "The Mercedes-Benz brand was born from rival inventors.",
       "body": "Karl Benz and Gottlieb Daimler independently developed early gasoline-powered automobiles in the late 19th century. Their companies merged in 1926 to form Daimler-Benz, later branding vehicles as Mercedes-Benz. The name ‘Mercedes’ came from the daughter of an influential automobile distributor. Competition and collaboration shaped the modern auto industry.",
       "tags": ["Modern History","Technology"]
     },
     {
       "title": "The inventor of the diesel engine vanished at sea.",
       "body": "In September 1913, Rudolf Diesel disappeared while traveling by ship from Belgium to England. His cabin was found undisturbed, and his body was never conclusively identified. Theories range from suicide to political assassination due to his industrial influence. His disappearance occurred just before World War I. Diesel engines later became critical to World War I and World War II logistics, powering submarines, tanks, trucks, and generators, making Diesel’s invention foundational to modern mechanized warfare.",
       "tags": ["Modern History","Science"]
     },
     {
       "title": "Johnny Manziel became the first and only true freshman quarterback to win the Heisman Trophy.",
       "body": "In 2012, Texas A&M quarterback Johnny Manziel won the Heisman Trophy during his redshirt freshman season. He led the SEC in total offense and defeated top-ranked Alabama. The award broke tradition, as freshmen had rarely been considered. Manziel’s improvisational style reshaped modern college quarterback play. His rise reflected the growing influence of spread offenses.",
       "tags": ["U.S. History","Sports"]
     },
     {
       "title": "Ancient Rome had a centralized grain welfare system.",
       "body": "By the late Roman Republic, the government distributed free or subsidized grain to hundreds of thousands of citizens. Known as the annona, it helped prevent unrest among the urban poor. Emperors used food supply as a political tool. Public welfare was tied directly to stability. Hunger could threaten imperial authority.",
       "tags": ["Ancient History","Politics"]
     },
     {
       "title": "The Mona Lisa was once stolen and went missing for years.",
       "body": "In 1911, Italian worker Vincenzo Peruggia stole the Mona Lisa from the Louvre. The painting disappeared for over two years before resurfacing in Florence. The theft made the artwork internationally famous. Media attention elevated it to icon status. Crime transformed art history.",
       "tags": ["Art History","Crime"]
     },
     {
       "title": "Ancient Greek theaters were engineered for perfect acoustics.",
       "body": "Greek theaters like Epidaurus were built into hillsides with precise stone seating. The design amplified sound naturally, allowing actors to be heard clearly. No electronic amplification was needed. Architecture and performance were inseparable. Engineering elevated storytelling.",
       "tags": ["Ancient History","Architecture"]
     },
     {
      "title": "A daring art heist left an American museum permanently altered.",
      "body": "In March 1990, thieves disguised as police officers stole 13 artworks from the Isabella Stewart Gardner Museum in Boston. The stolen works included pieces by Rembrandt, Vermeer, and Degas, valued at over $500 million. The crime remains the largest unsolved art theft in history. Empty frames still hang in the galleries by the founder’s request. The absence itself has become part of the museum’s narrative.",
      "tags": ["Art History","Crime"]
    },
    {
      "title": "Jesuit astronomers helped fix the calendar we still use today.",
      "body": "The ancient Roman calendar drifted out of sync with the solar year, requiring political adjustments and arbitrary leap months. In 1582, Pope Gregory XIII introduced the Gregorian calendar, designed with the help of Jesuit mathematicians and astronomers such as Christopher Clavius. The reform corrected leap-year errors in the Julian system and realigned dates with the equinox. Ten days were removed to restore seasonal accuracy. Modern global timekeeping still depends on this Jesuit-led scientific correction.",
      "tags": ["History of Science","Religion"]
    },
     {
       "title": "The Roman calendar still shapes how we measure time.",
       "body": "Months such as March, July, and August trace back to ancient Rome. Julius Caesar reformed the calendar in 46 BCE to fix seasonal drift. Later adjustments refined leap years. Modern timekeeping inherits imperial decisions. Even calendars reflect political power.",
       "tags": ["Ancient History","Time"]
     },
     {
       "title": "Medieval knights rarely wore full suits of armor into battle.",
       "body": "Complete plate armor was expensive and often reserved for tournaments. In combat, soldiers prioritized mobility and endurance. Armor evolved with weapon technology. Hollywood exaggerates medieval warfare. Reality favored practicality over spectacle.",
       "tags": ["Medieval History","War"]
     },
     {
       "title": "Ancient China used seismographs nearly 2,000 years ago.",
       "body": "In 132 CE, Chinese scholar Zhang Heng created a device to detect distant earthquakes. The seismograph used pendulums and dragon-shaped mechanisms. It indicated direction rather than magnitude. Scientific observation predates modern instruments. Innovation flourished early in East Asia.",
       "tags": ["Ancient History","Science"]
     },
     {
       "title": "The Black Death reshaped Europe’s economy.",
       "body": "The plague killed up to half of Europe’s population in the 14th century. Labor shortages increased wages for surviving workers. Feudal structures weakened as peasants gained leverage. Death accelerated social change. Catastrophe altered class dynamics.",
       "tags": ["Medieval History","Economics"]
     },
     {
       "title": "The first maps were more symbolic than accurate.",
       "body": "Medieval maps often placed Jerusalem at the center of the world. Geography reflected religious belief rather than physical space. Accuracy improved with exploration. Maps reveal worldview as much as location. Knowledge followed culture.",
       "tags": ["Medieval History","Cartography"]
     },
     {
       "title": "Ancient Rome had traffic laws.",
       "body": "Julius Caesar banned wheeled traffic during daylight hours in Rome. Congestion and noise disrupted daily life. Delivery vehicles moved at night. Urban planning responded to crowding. City problems are timeless.",
       "tags": ["Ancient History","Urban Life"]
     },
     {
       "title": "The first known novel was written in ancient Japan.",
       "body": "The Tale of Genji was written by Murasaki Shikibu around 1000 CE. The work explored emotion, politics, and court life. It predates European novels by centuries. Literary sophistication existed worldwide. Storytelling crossed cultures early.",
       "tags": ["Asian History","Literature"]
     },
     {
       "title": "Ancient Egyptians tracked time using star cycles.",
       "body": "Egyptians used stellar movements to predict Nile flooding. Astronomy guided agriculture and religion. Temples aligned with celestial events. Science and spirituality overlapped. Survival depended on observation.",
       "tags": ["Ancient History","Astronomy"]
     },
     {
       "title": "The first modern stock exchange opened in Amsterdam.",
       "body": "In 1602, the Dutch East India Company issued public shares. Trading occurred at the Amsterdam Stock Exchange. Investors shared risk and profit. Capital markets emerged from global trade. Finance reshaped empire-building.",
       "tags": ["Modern History","Economics"]
     },
     {
       "title": "Ancient Sparta valued discipline over art.",
       "body": "Spartan society prioritized military training from childhood. Art and luxury were discouraged. Discipline defined citizenship. Cultural identity shaped governance. Strength replaced creativity.",
       "tags": ["Ancient History","Society"]
     },
     {
       "title": "The printing press fueled the Protestant Reformation.",
       "body": "Johannes Gutenberg’s press spread ideas rapidly after 1450. Martin Luther’s writings circulated widely. Authority was challenged through mass literacy. Technology amplified dissent. Information transformed faith.",
       "tags": ["Early Modern History","Religion"]
     },
     {
       "title": "Ancient Romans used lead pipes despite health risks.",
       "body": "Roman aqueducts delivered water through lead piping. Some scholars link lead exposure to health problems. Romans valued durability over toxicity awareness. Infrastructure outpaced science. Progress came with costs.",
       "tags": ["Ancient History","Engineering"]
     },
     {
       "title": "The Cold War never officially became a war.",
       "body": "The U.S. and Soviet Union avoided direct conflict through proxy wars. Nuclear deterrence prevented full-scale confrontation. Ideology drove global tension. Fear preserved peace. Power balanced on restraint.",
       "tags": ["Modern History","Cold War"]
     },
     {
       "title": "Ancient Greece had professional athletes.",
       "body": "Successful Olympic competitors received prizes and pensions. City-states funded training. Fame followed victory. Sports created social mobility. Athletics became a career.",
       "tags": ["Ancient History","Sports"]
     },
     {
       "title": "The first census was conducted in ancient Rome.",
       "body": "Roman censuses recorded citizens, property, and military eligibility. They shaped taxation and representation. Citizenship carried obligations. Data governed empire. Administration enabled control.",
       "tags": ["Ancient History","Politics"]
     },
     {
       "title": "The Leaning Tower of Pisa began leaning during construction.",
       "body": "Soft soil caused the tower to tilt by its third floor in 1178. Builders adjusted later levels to compensate. The flaw became its defining feature. Failure created fame. Imperfection endured.",
       "tags": ["Medieval History","Architecture"]
     },
     {
       "title": "Ancient Rome used concrete stronger than modern formulas.",
       "body": "Roman concrete incorporated volcanic ash. It resisted seawater erosion. Structures still stand today. Material science exceeded expectations. Durability became legacy.",
       "tags": ["Ancient History","Engineering"]
     },
     {
       "title": "The Aztec capital rivaled European cities in size.",
       "body": "Tenochtitlán housed over 200,000 people. Canals and causeways structured the city. Spanish conquerors were astonished. Indigenous urbanism matched Europe. Civilization thrived independently.",
       "tags": ["Pre-Columbian History","Urban Life"]
     },
     {
       "title": "Medieval monks preserved ancient knowledge.",
       "body": "Monasteries copied classical texts by hand. Literacy survived political collapse. Religious devotion protected secular learning. Scholarship endured isolation. Knowledge survived through faith.",
       "tags": ["Medieval History","Education"]
     },
     {
       "title": "Ancient Rome had public toilets with no privacy.",
       "body": "Latrines featured communal seating. Hygiene differed from modern norms. Social interaction continued even there. Public life was shared. Privacy evolved later.",
       "tags": ["Ancient History","Daily Life"]
     },
     {
       "title": "The first space race began during the Cold War.",
       "body": "The Soviet launch of Sputnik in 1957 shocked the United States. Space became a proxy for technological dominance. Science served politics. Exploration mirrored rivalry. Orbits reflected ideology.",
       "tags": ["Modern History","Space"]
     },
     {
       "title": "Ancient Romans bet heavily on gladiator fights.",
       "body": "Gladiators gained fan followings and endorsements. Betting was common. Violence became entertainment. Spectacle reinforced control. Blood fueled distraction.",
       "tags": ["Ancient History","Entertainment"]
     },
     {
       "title": "Medieval castles doubled as administrative centers.",
       "body": "They housed courts, storage, and governance. Lords ruled from fortified homes. Power centralized physically. Authority had walls. Defense and rule merged.",
       "tags": ["Medieval History","Politics"]
     },
     {
       "title": "Ancient Persians practiced religious tolerance.",
       "body": "The Achaemenid Empire allowed diverse faiths. Local customs were respected. Stability came through inclusion. Governance valued diversity. Empire thrived through flexibility.",
       "tags": ["Ancient History","Religion"]
     },
     {
       "title": "The first airplanes were built of wood and fabric.",
       "body": "Early aircraft relied on lightweight materials. Flight was fragile. Engineering advanced rapidly. Innovation took risk. Aviation transformed warfare and travel.",
       "tags": ["Modern History","Aviation"]
     },
     {
       "title": "Ancient Rome had fire brigades.",
       "body": "Marcus Licinius Crassus formed private firefighting crews. They charged property owners before acting. Fire exposed inequality. Emergency services evolved slowly. Profit shaped safety.",
       "tags": ["Ancient History","Urban Life"]
     },
     {
       "title": "The Renaissance revived classical philosophy.",
       "body": "Humanists rediscovered Greek and Roman texts. Art and science flourished. Curiosity replaced dogma. Knowledge rebounded. Europe redefined itself.",
       "tags": ["Early Modern History","Culture"]
     },
     {
       "title": "Ancient sailors navigated using stars and wind patterns.",
       "body": "Mediterranean mariners relied on celestial navigation. Knowledge passed orally. Exploration required skill and memory. Travel depended on nature. The sea demanded mastery.",
       "tags": ["Ancient History","Navigation"]
     },
     {
       "title": "The first public museums emerged in the 18th century.",
       "body": "Institutions like the British Museum opened collections to the public. Knowledge became accessible. Museums reshaped education. Culture democratized. Art left private halls.",
       "tags": ["Modern History","Museums"]
     }

    ]
    """
    // Small seed for emergency fallback only
    static let seed: [Fact] = [
        Fact(title: "On July 20, 1969, humans first walked on the Moon.",
             body: "Neil Armstrong and Buzz Aldrin spent about 2.5 hours outside the lunar module Eagle during Apollo 11, while Michael Collins orbited above in Columbia.",
             tags: ["U.S. History", "Space"],
             sourceURL: URL(string: "https://www.nasa.gov/")),
        Fact(title: "The Rosetta Stone unlocked Egyptian hieroglyphs.",
             body: "Discovered in 1799, its three scripts—hieroglyphic, demotic, and Greek—let Champollion crack hieroglyphs in 1822.",
             tags: ["Ancient History", "Egypt"]),
        Fact(title: "Ada Lovelace is often called the first computer programmer.",
             body: "In 1843 she wrote an algorithm for Babbage’s Analytical Engine and imagined general-purpose computing.",
             tags: ["Pop Culture", "Technology"])
        
    ]
}
