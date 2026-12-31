class_name DB
# Toutes les données du jeu : sorts, talents, objets, recettes, ennemis, lieux, quêtes
const EL:={"feu":Color(1.,.50,.18),"glace":Color(.45,.80,1.),"foudre":Color(.72,.62,1.),"arcane":Color(.30,.85,.95),"physique":Color(.92,.90,.85),"temps":Color(1.,.82,.42),"ombre":Color(.66,.28,.95)}
const RAR:=[["Commun",Color(.82,.80,.74)],["Rare",Color(.40,.66,1.)],["Épique",Color(.76,.45,1.)],["Légendaire",Color(1.,.68,.22)]]
const SPELLS:={
"trait":{"n":"Trait de feu","el":"feu","mana":7,"cd":.6,"dmg":17,"d":"Une flammèche dense qui traque sa cible et peut l'embraser."},
"nova":{"n":"Nova de givre","el":"glace","mana":20,"cd":7.,"dmg":20,"d":"Une couronne de glace jaillit autour de toi, blesse et ralentit tous les ennemis proches."},
"eclair":{"n":"Éclair en chaîne","el":"foudre","mana":24,"cd":5.5,"dmg":26,"d":"La foudre frappe une cible puis bondit d'ennemi en ennemi."},
"lance":{"n":"Lance de glace","el":"glace","mana":18,"cd":4.,"dmg":44,"d":"Un javelot de glace qui transperce tout sur son passage et gèle les cibles déjà ralenties."},
"meteore":{"n":"Météore","el":"feu","mana":42,"cd":14.,"dmg":95,"d":"Un rocher incandescent s'abat sur la zone visée après un court délai."},
"ralentir":{"n":"Ralentir le temps","el":"temps","mana":26,"cd":18.,"dmg":0,"d":"Le monde entier tourne au quart de sa vitesse. Pas toi."},
"rembobiner":{"n":"Rembobiner","el":"temps","mana":24,"cd":16.,"dmg":0,"d":"Tu reviens là où tu étais il y a quatre secondes, avec la vie que tu avais alors."},
"stase":{"n":"Bulle de stase","el":"temps","mana":30,"cd":13.,"dmg":0,"d":"Fige les ennemis dans une bulle. Les coups reçus s'y accumulent et éclatent à la fin."}}
const SPELL_ORDER:=["trait","nova","eclair","lance","meteore","ralentir","rembobiner","stase"]
const TREE:=[
["Pyromancie","feu",[["braises","Braises vives",3,"+12 % de dégâts de feu par rang."],["combustion","Combustion",3,"Le Trait de feu embrase la cible : +5 dégâts par seconde et par rang."],["u_meteore","Météore",1,"Débloque le sort Météore."],["coeur","Cœur ardent",3,"+6 % de chances de coup critique par rang."],["phenix","Cendres du phénix",1,"Un coup mortel te laisse en vie avec la moitié de ta santé. Une fois toutes les deux minutes."]]],
["Tempête","foudre",[["gel","Gel profond",3,"Ralentissements et gels durent 30 % de plus par rang."],["u_eclair","Éclair en chaîne",1,"Débloque le sort Éclair en chaîne."],["conduc","Conducteur",3,"L'éclair rebondit une fois de plus et gagne 10 % de dégâts par rang."],["u_lance","Lance de glace",1,"Débloque le sort Lance de glace."],["orage","Œil du cyclone",3,"+10 % de dégâts de glace et de foudre par rang."]]],
["Chronomancie","temps",[["sablier","Sablier plein",3,"Les effets temporels durent 1 seconde de plus par rang."],["reflexe","Pas d'avance",3,"Esquiver coûte 12 % d'endurance en moins par rang et te rend 4 points de mana."],["paradoxe","Paradoxe",3,"Changer d'époque inflige 25 dégâts par rang autour de toi."],["echo","Écho",3,"8 % de chances par rang qu'un sort soit lancé gratuitement et sans délai."],["heures","Maître des heures",1,"Tous les délais de sorts sont réduits de 20 %."]]]]
const STATS:=[["vig","Vigueur","Santé et résistance aux coups"],["esp","Esprit","Mana et régénération"],["pui","Puissance","Dégâts des sorts"],["agi","Agilité","Endurance, mêlée et critiques"]]
# type : arme, robe, bijou, conso, ingr, quete
const ITEMS:={
"baton1":{"n":"Bâton d'apprenti","t":"arme","pow":0,"mel":12,"p":20,"m":1,"d":"Un frêne poli par des années de corvées et d'exercices."},
"baton2":{"n":"Bâton de frêne cerclé","t":"arme","pow":6,"mel":16,"p":110,"m":1,"d":"Trois cercles de bronze guident le flux des arcanes."},
"baton3":{"n":"Bâton runique","t":"arme","pow":13,"mel":21,"p":290,"m":2,"d":"Ses runes s'éclairent lorsqu'on ment à voix haute. Pratique en négociation."},
"baton4":{"n":"Bâton des Veilleurs","t":"arme","pow":21,"mel":27,"p":620,"m":2,"d":"Porté par l'ordre qui gardait la crypte. Le bois est froid comme la pierre."},
"baton5":{"n":"Sceptre des Heures","t":"arme","pow":34,"mel":36,"p":1600,"m":3,"d":"Son cristal bat une seconde sur deux. L'autre seconde, il l'a gardée."},
"robe1":{"n":"Robe d'apprenti","t":"robe","arm":4,"p":15,"d":"Rapiécée aux coudes. Sent encore l'encre et la suie."},
"robe2":{"n":"Manteau du voyageur","t":"robe","arm":9,"p":120,"d":"Doublé de laine de Valombre, il a vu plus de routes que toi."},
"robe3":{"n":"Robe du Veilleur","t":"robe","arm":16,"p":330,"d":"Tissée de fils d'argent qui détournent les coups et les mauvais rêves."},
"robe4":{"n":"Mantelet d'écailles sombres","t":"robe","arm":24,"p":700,"d":"Personne ne sait quelle bête portait ces écailles. Tant mieux."},
"robe5":{"n":"Habit du Chronomage","t":"robe","arm":36,"p":1700,"d":"L'étoffe ne vieillit pas : elle rajeunit un peu chaque nuit."},
"anneau1":{"n":"Anneau de cuivre","t":"bijou","p":45,"b":{"vig":1},"d":"Il verdit le doigt, mais il réchauffe le cœur."},
"anneau2":{"n":"Anneau de saphir","t":"bijou","p":190,"b":{"esp":3},"d":"Une goutte de lac prise dans l'argent."},
"anneau3":{"n":"Chevalière du loup","t":"bijou","p":210,"b":{"agi":3},"d":"Une empreinte de patte gravée à l'intérieur, contre la peau."},
"amulette1":{"n":"Amulette d'ambre","t":"bijou","p":260,"b":{"pui":3},"d":"Un insecte y dort depuis avant les royaumes."},
"amulette2":{"n":"Pendule de l'horlogère","t":"bijou","p":900,"b":{"pui":4,"esp":4},"d":"Il oscille dans le mauvais sens quand le danger approche."},
"potion_vie":{"n":"Potion de vie","t":"conso","p":18,"fx":{"hp":70},"c":Color(.9,.15,.15),"d":"Rend 70 points de santé."},
"potion_vie2":{"n":"Grande potion de vie","t":"conso","p":48,"fx":{"hp":180},"c":Color(1.,.2,.3),"d":"Rend 180 points de santé."},
"potion_mana":{"n":"Potion de mana","t":"conso","p":18,"fx":{"mp":70},"c":Color(.2,.45,1.),"d":"Rend 70 points de mana."},
"elixir":{"n":"Élixir du Temps","t":"conso","p":95,"fx":{"cd":1,"mp":60},"c":Color(1.,.8,.3),"d":"Réinitialise tous les délais de sorts et rend 60 points de mana."},
"philtre":{"n":"Philtre de fureur","t":"conso","p":60,"fx":{"buff":60},"c":Color(1.,.45,.1),"d":"+25 % de dégâts pendant une minute."},
"pain":{"n":"Pain de Valombre","t":"conso","p":6,"fx":{"hp":25},"c":Color(.8,.6,.3),"d":"Encore chaud, à cent ans près. Rend 25 points de santé."},
"chelidoine":{"n":"Chélidoine","t":"ingr","p":4,"d":"Fleur jaune au suc doré. Elle ne pousse plus au Présent."},
"ortie":{"n":"Ortie royale","t":"ingr","p":3,"d":"Pique autant qu'elle soigne."},
"croc":{"n":"Croc de loup d'ombre","t":"ingr","p":9,"d":"Il reste froid, même près du feu."},
"os":{"n":"Os ancien","t":"ingr","p":6,"d":"Gravé d'un nom que plus personne ne prononce."},
"essence":{"n":"Essence spectrale","t":"ingr","p":14,"d":"Un soupir mis en bouteille."},
"fer":{"n":"Fer noir","t":"ingr","p":22,"d":"Minerai lourd que Brann sait faire chanter. Sert à renforcer les bâtons."},
"coeur_pierre":{"n":"Cœur de pierre","t":"ingr","p":80,"d":"Il bat encore. Très, très lentement."},
"montre":{"n":"Montre brisée","t":"quete","d":"Ses aiguilles tournent quand tu penses à hier."},
"montre2":{"n":"Montre des Deux Âges","t":"quete","d":"Reforgée. Trois éclats battent sous le verre comme un seul cœur."},
"aube":{"n":"Éclat de l'Aube","t":"quete","d":"Tiède et rosé. On y entend chanter un coq très lointain."},
"zenith":{"n":"Éclat du Zénith","t":"quete","d":"Il ne projette aucune ombre."},
"crepuscule":{"n":"Éclat du Crépuscule","t":"quete","d":"Lourd comme la fin d'une bonne journée."},
"graine":{"n":"Gland du Vieux Chêne","t":"quete","d":"Selon Maela, cet arbre-là pousse droit devant lui, même au-dessus de l'eau."},
"lettre":{"n":"Lettre scellée","t":"quete","d":"« À ouvrir dans cent ans. » La cire porte la clef de l'auberge."},
"reponse":{"n":"Réponse d'Odile","t":"quete","d":"L'encre est presque effacée. L'écriture tremble, mais c'est la même main."},
"marteau":{"n":"Marteau de Brann","t":"quete","d":"Perdu hier, retrouvé cent ans plus tard. Pas une trace de rouille."},
"livre1":{"n":"Journal d'un Veilleur","t":"quete","d":"« Le sol de la crypte n'est solide que dans les souvenirs. »"}}
const RECIPES:=[["potion_vie",1,{"chelidoine":2,"ortie":1}],["potion_vie2",1,{"chelidoine":3,"croc":1,"potion_vie":1}],["potion_mana",1,{"ortie":2,"essence":1}],["philtre",1,{"croc":2,"ortie":1}],["elixir",1,{"essence":2,"os":2,"chelidoine":1}]]
const SHOP:={"silvere":["potion_vie","potion_mana","potion_vie2","elixir","baton2","robe2","anneau1","anneau2","anneau3","amulette1","baton3","robe3","fer"],"odile":["pain","potion_vie","ortie"],"brann":["baton2","baton3","baton4","robe3","robe4","fer"],"maela":["potion_vie","potion_mana","potion_vie2","philtre","chelidoine","ortie"]}
# ennemis : hp, dégâts, vitesse, portée, xp, or
const EN:={
"loup":{"n":"Loup d'ombre","m":"crea/wolf","hp":42,"dmg":9,"sp":5.6,"rng":1.9,"xp":16,"or":0,"r":.45,"h":1.,"res":{"feu":1.4,"ombre":.5},"loot":[["croc",.6]],"atk":["atk1"],"wind":.42,"cdn":1.5,"arm":2,"d":"Ils n'ont pas d'ombre : ils sont l'ombre. Le feu les met en déroute."},
"goule":{"n":"Goule","m":"chars/ghoul","hp":55,"dmg":11,"sp":2.6,"rng":1.7,"xp":18,"or":5,"r":.4,"h":1.8,"res":{"feu":1.35,"glace":.8},"loot":[["os",.4],["potion_vie",.12]],"atk":["claw1","claw2"],"wind":.55,"cdn":1.7,"arm":2,"d":"Des villageois que le Temps a oubliés de reprendre. Lents, mais tenaces."},
"goule_f":{"n":"Goule hurlante","m":"chars/ghoul_f","hp":46,"dmg":10,"sp":3.4,"rng":1.7,"xp":20,"or":6,"r":.4,"h":1.7,"res":{"feu":1.35,"glace":.8},"loot":[["os",.4],["essence",.2]],"atk":["claw2","claw1"],"wind":.45,"cdn":1.4,"arm":1,"d":"Plus vive que ses sœurs. Son cri glace l'échine."},
"squelette":{"n":"Veilleur déchu","m":"chars/skeleton","hp":72,"dmg":15,"sp":3.1,"rng":2.3,"xp":28,"or":9,"r":.4,"h":1.8,"res":{"feu":.8,"glace":.5,"foudre":1.35,"physique":1.3},"loot":[["os",.8],["fer",.12]],"atk":["atk1","atk2"],"wind":.5,"cdn":1.6,"arm":5,"w":"estoc","d":"L'ordre avait juré de veiller à jamais. Le serment tient toujours."},
"cultiste":{"n":"Adepte du Chronophage","m":"chars/cultist","hp":66,"dmg":14,"sp":3.0,"rng":15.,"xp":34,"or":16,"r":.4,"h":1.8,"res":{"ombre":.3,"arcane":1.2},"loot":[["essence",.4],["potion_mana",.2]],"atk":["cast1"],"wind":.6,"cdn":2.4,"arm":3,"proj":true,"d":"Ils ont offert leurs années à Morvahn. Il en veut d'autres."},
"spectre":{"n":"Spectre des brumes","m":"chars/cultist","hp":58,"dmg":16,"sp":4.0,"rng":1.9,"xp":36,"or":0,"r":.4,"h":1.8,"ghost":true,"res":{"physique":.25,"feu":1.1,"foudre":1.3,"glace":.6},"loot":[["essence",.9]],"atk":["claw1"],"wind":.4,"cdn":1.8,"arm":0,"d":"Les armes le traversent. Les sorts, non."},
"brute":{"n":"Gromm, le Portier rouillé","m":"chars/brute","hp":620,"dmg":30,"sp":3.0,"rng":2.9,"xp":240,"or":120,"r":.7,"h":2.6,"sc":1.32,"boss":true,"res":{"feu":.9,"foudre":1.35},"loot":[["baton3",1.],["fer",1.],["potion_vie2",1.]],"atk":["chop","atk2"],"wind":.8,"cdn":2.1,"arm":8,"w":"hammer","slam":true,"d":"Il gardait la porte du fort. La porte est tombée. Pas lui."},
"golem":{"n":"Golem de la carrière","m":"chars/golem","hp":780,"dmg":34,"sp":2.3,"rng":3.4,"xp":260,"or":0,"r":1.,"h":3.2,"sc":1.7,"boss":true,"res":{"feu":.55,"glace":1.1,"foudre":.7,"physique":.6,"arcane":1.3},"loot":[["coeur_pierre",1.],["fer",1.],["fer",1.]],"atk":["chop","claw1"],"wind":.95,"cdn":2.5,"arm":14,"slam":true,"d":"La pierre a la mémoire longue et la main lourde."},
"gardien":{"n":"Le Gardien du Bois-Creux","m":"crea/forest","hp":900,"dmg":32,"sp":3.4,"rng":3.4,"xp":320,"or":0,"r":1.,"h":3.4,"sc":.17,"boss":true,"res":{"feu":1.5,"glace":.9,"foudre":.8},"loot":[["baton4",1.],["amulette1",1.]],"atk":["Attack"],"wind":.7,"cdn":2.2,"arm":9,"slam":true,"d":"La forêt lui a confié sa colère. Il en prend grand soin."},
"roi_os":{"n":"Sire Edran, premier Veilleur","m":"chars/skeleton","hp":860,"dmg":30,"sp":3.5,"rng":3.1,"xp":320,"or":160,"r":.6,"h":2.7,"sc":1.45,"boss":true,"res":{"feu":.8,"glace":.4,"foudre":1.3,"physique":1.2},"loot":[["robe3",1.],["potion_vie2",1.],["livre1",0.]],"atk":["atk1","atk2","atk3"],"wind":.55,"cdn":1.7,"arm":10,"w":"estoc","slam":true,"d":"Il a fermé la crypte de l'intérieur, et avalé la clef."},
"boss":{"n":"Morvahn le Chronophage","m":"chars/boss","hp":2600,"dmg":34,"sp":3.6,"rng":3.2,"xp":2000,"or":0,"r":.6,"h":2.7,"sc":1.4,"boss":true,"res":{"ombre":0.,"temps":0.},"loot":[],"atk":["atk1","atk2","atk3"],"wind":.6,"cdn":1.6,"arm":12,"w":"estoc","slam":true,"d":"Horloger royal de Valombre. Il voulait seulement une heure de plus."}}
# points d'apparition : type, x, z, époque, nombre, rayon, clef unique
const SPAWNS:=[["loup",-150,52,1,3,9,""],["loup",-122,22,1,3,9,""],["loup",-168,20,1,2,7,""],["loup",-140,-18,0,3,9,""],["loup",-60,-118,0,3,10,""],["loup",60,170,0,3,9,""],["loup",40,196,1,3,9,""],
["goule",-46,86,0,2,7,""],["goule",-2,112,0,2,8,""],["goule_f",24,104,0,2,7,""],["goule",-24,136,0,2,7,""],["goule_f",-52,116,0,1,4,""],["goule",-68,2,0,2,7,""],["goule",8,16,0,2,8,""],["goule_f",-92,92,0,2,7,""],
["squelette",-166,128,0,2,6,""],["squelette",-138,126,0,2,6,""],["squelette",-152,120,0,1,4,""],
["cultiste",74,-108,0,2,6,""],["cultiste",104,-134,0,2,6,""],["goule",92,-122,0,2,7,""],["cultiste",128,-158,0,1,3,""],["cultiste",150,-168,0,1,3,""],["squelette",134,-170,0,2,5,""],["brute",146,-164,0,1,0,"brute"],
["cultiste",-60,-160,1,2,6,""],["cultiste",-104,-160,1,2,6,""],["loup",-30,-150,1,3,9,""],["golem",-84,-184,0,1,0,"golem"],["gardien",-140,33,0,1,0,"gardien"],["spectre",101,88,0,2,5,"ilot"],["spectre",96,80,0,1,3,"ilot2"],["spectre",-150,152,0,1,4,""],["goule",150,60,0,2,6,""],["spectre",20,60,0,1,6,""]]
const CHESTS:=[["c1",-128,-82,0,["potion_vie","potion_mana","pain"],30],["c2",-60.5,71,1,["robe2"],25],["c3",-47,126,0,["potion_vie","os","fer"],40],["c4",131,-172,-1,["fer","potion_vie2","anneau2"],80],["c5",150,-150,0,["amulette1"],120],["c6",-168,150,0,["anneau3","os"],50],["c7",-92,-190,0,["fer","fer","elixir"],70],["c8",-164,36,-1,["baton2","croc"],45],["c9",60,176,1,["robe3"],90],["c10",107,80,0,["potion_vie2","potion_mana","essence"],70],["c11",-14,-30,-1,["potion_mana","ortie"],25],["c12",176,40,0,["amulette2"],150],["c13",38,122,0,["philtre","pain"],35]]
const HERBS:=[["chelidoine",-60,60],["chelidoine",-72,52],["chelidoine",-80,72],["chelidoine",-66,84],["chelidoine",-90,60],["chelidoine",-44,52],["chelidoine",20,44],["chelidoine",32,60],["chelidoine",-30,40],["ortie",-42,142],["ortie",4,146],["ortie",46,128],["ortie",-100,-30],["ortie",-78,-52],["ortie",-20,10],["ortie",34,20],["ortie",-104,80],["ortie",70,-96],["ortie",100,-116],["ortie",-52,-90]]
const TRAVEL:={"cercle":["Cercle des Heures",Vector2(-110,-56)],"village":["Valombre",Vector2(-10,92)],"pont":["Pont de la Gorge",Vector2(12,-76)],"fort":["Fort d'Ombrecime",Vector2(121,-141)],"cimetiere":["Cimetière des Veilleurs",Vector2(-150,132)],"rive":["Rive du Saule",Vector2(50,97)],"carriere":["Carrière abandonnée",Vector2(-84,-158)],"bois":["Le Bois-Creux",Vector2(-118,40)]}
const PLACES:=[["Cercle des Heures",-110,-70,26],["Valombre",-10,100,55],["Pont de la Gorge",30,-85,24],["Fort d'Ombrecime",140,-160,48],["Cimetière des Veilleurs",-150,135,36],["Carrière abandonnée",-84,-180,34],["Îlot du Crépuscule",99,84,20],["Le Bois-Creux",-140,30,46],["Rive du Saule",52,96,14]]
const QUESTS:={
"m1":{"t":"L'Éveil","main":true,"xp":60,"or":0,"st":[["Approche-toi de l'autel, au centre du cercle de pierres.",Vector2(-110,-70),-1],["Repousse les goules attirées par la Montre.",Vector2(-110,-62),0],["Parle au vieil homme près des pierres.",Vector2(-104,-64),-1],["Touche la Montre pour basculer dans le Passé.",Vector2(-104,-64),1],["Reviens parler à Maître Orvane.",Vector2(-104,-64),-1]]},
"m2":{"t":"Valombre, il y a cent ans","main":true,"xp":80,"or":30,"st":[["Dans le Passé, rejoins Valombre et parle au capitaine Aldric.",Vector2(-6,82),1]]},
"m3a":{"t":"L'Éclat de l'Aube","main":true,"xp":180,"or":60,"st":[["Franchis la gorge : le pont est intact dans le Passé.",Vector2(46,-93),1],["Entre dans le Fort d'Ombrecime. Sa porte n'existe plus au Présent.",Vector2(122,-142),0],["Affronte Gromm, le Portier rouillé.",Vector2(146,-164),0],["Prends l'Éclat de l'Aube dans la cour du fort.",Vector2(148,-172),0]]},
"m3b":{"t":"L'Éclat du Zénith","main":true,"xp":220,"or":60,"st":[["Trouve l'entrée de la Crypte des Veilleurs, au cimetière.",Vector2(-150,140),-1],["Traverse la crypte. Ce qui s'est effondré existe encore dans le Passé.",null,-1],["Vaincs Sire Edran, le premier Veilleur.",null,0],["Prends l'Éclat du Zénith.",null,-1]]},
"m3c":{"t":"L'Éclat du Crépuscule","main":true,"xp":180,"or":60,"st":[["Demande à Maela, la guérisseuse, comment atteindre l'îlot du lac.",Vector2(-22,121),1],["Dans le Passé, plante le gland sur la Rive du Saule.",Vector2(52,95),1],["Au Présent, suis le tronc du Vieux Chêne jusqu'à l'îlot.",Vector2(97,84),0],["Prends l'Éclat du Crépuscule.",Vector2(101,81),0]]},
"m4":{"t":"Reforger la Montre","main":true,"xp":250,"or":0,"st":[["Apporte les trois Éclats à Brann, le forgeron, dans le Passé.",Vector2(13,90),1]]},
"m5":{"t":"Le Cœur de l'Horloge","main":true,"xp":0,"or":0,"st":[["Retrouve Maître Orvane au Cercle des Heures.",Vector2(-104,-64),-1],["Franchis le portail du cercle, au Présent.",Vector2(-110,-70),0],["Vaincs Morvahn le Chronophage.",null,-1],["Décide du sort du Temps.",null,-1]]},
"s1":{"t":"Loups d'ombre","xp":120,"or":60,"st":[["Élimine 6 loups d'ombre près du Bois-Creux.",Vector2(-140,40),1,6],["Retourne voir Hugo, à Valombre.",Vector2(-24,94),1]]},
"s2":{"t":"Les herbes de Maela","xp":90,"or":35,"st":[["Cueille 5 chélidoines dans les prés du Passé.",Vector2(-68,66),1,5],["Rapporte les chélidoines à Maela.",Vector2(-22,121),1]]},
"s3":{"t":"Perdu hier, retrouvé demain","xp":160,"or":80,"st":[["Le marteau de Brann est tombé dans la carrière. Cherche-le au Présent.",Vector2(-84,-184),0],["Rapporte le marteau à Brann, dans le Passé.",Vector2(13,90),1]]},
"s4":{"t":"Une lettre pour dans cent ans","xp":140,"or":50,"st":[["Au Présent, porte la lettre dans les ruines de l'auberge.",Vector2(-33,97),0],["Rapporte la réponse à Odile, dans le Passé.",Vector2(-32,97),1]]},
"s5":{"t":"Le Gardien du Bois-Creux","xp":260,"or":120,"st":[["Au Présent, affronte la créature qui hante le Bois-Creux.",Vector2(-140,33),0],["Annonce la nouvelle à Maela.",Vector2(-22,121),1]]}}
const TIPS:=["Un mur te bloque ? Il n'existe peut-être pas dans l'autre époque.","Les spectres se moquent des coups de bâton. Pas de la foudre.","Le feu met les loups d'ombre en déroute.","Rembobiner te rend aussi la vie que tu avais quatre secondes plus tôt.","Les feux de camp soignent, sauvegardent et font passer le temps.","Une cible ralentie que frappe la Lance de glace gèle sur place.","Dans une bulle de stase, les coups s'accumulent puis éclatent d'un seul coup.","Ce que tu plantes hier pousse aujourd'hui.","La chélidoine ne pousse plus au Présent. Fais tes réserves dans le Passé.","Brann peut renforcer ton bâton avec du fer noir."]
static func xp_need(l:int)->int: return int(60*pow(l,1.55))
static func item_name(it)->String: var b=ITEMS[it.id]; return b.n+(" +%d"%it.up if it.get("up",0)>0 else "")
static func item_color(it)->Color: return RAR[it.get("rar",0)][1]
