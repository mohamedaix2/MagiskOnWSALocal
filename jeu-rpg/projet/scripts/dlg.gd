class_name Dlg
# Dialogues. Chaque nœud : [texte, [[réponse, suite, condition, action], ...]]
const WHO:={"orvane":"Maître Orvane","aldric":"Capitaine Aldric","brann":"Brann le forgeron","maela":"Maela la guérisseuse","odile":"Odile l'aubergiste","silvere":"Silvère, marchand ambulant","hugo":"Hugo le berger","lise":"Lise","fantome":"Une silhouette pâle","morvahn":"Morvahn","tomas":"Tomas"}
const N:={
# --- Orvane
"orv1":["Doucement. Respire. Si tu lis encore l'heure sur cette Montre, c'est qu'elle t'a choisi, et qu'il me reste un peu d'espoir.",[["Qui es-tu ?","orv1a"],["Qu'est-ce que c'était que ces choses ?","orv1b"]]],
"orv1a":["Orvane. J'enseignais l'art des heures, du temps où il y avait des élèves. Ce cercle me retient hors du Temps : je ne vieillis pas, je ne pars pas. J'attends.",[["Et ces choses ?","orv1b"],["Tu attends quoi ?","orv1c"]]],
"orv1b":["Des goules. Hier encore, ils étaient boulangers, bergers, enfants. Il y a cent ans, Morvahn, l'horloger du roi, a voulu une heure de plus. Il l'a prise à tout le monde.",[["Tu attendais quoi, ici ?","orv1c"]]],
"orv1c":["Quelqu'un comme toi. La Montre relie deux âges : le Présent que tu foules, et Valombre telle qu'elle était, il y a un siècle. Le lieu est le même. L'heure, non. C'est la quatrième direction, celle que les cartes oublient.",[["Montre-moi.","orv1d"]]],
"orv1d":["Pose le pouce sur le verre et pense à hier. L'onde partira de toi. Je serai là, de l'autre côté : pour moi, c'est le même après-midi depuis cent ans.",[["J'essaie.","","","q:m1:3"]]],
"orv2":["Tu vois ? L'herbe est haute, les cloches sonnent, et personne ici ne sait ce qui vient. Prends aussi ceci : le geste qui ralentit le monde. Il te sauvera plus d'une fois.",[["Que dois-je faire ?","orv2a"]]],
"orv2a":["Descends à Valombre, dans le Passé. Le capitaine Aldric surveille le Fort où Morvahn travaillait. Il sait peut-être où sont passés les trois Éclats d'Heure. Sans eux, la Montre n'ouvrira pas le Cœur de l'Horloge.",[["J'y vais.","","","orv2"]]],
"orv3":["Le Temps est patient. Moi, beaucoup moins. Où en es-tu ?",[["Rappelle-moi ce que je cherche.","orv3a"],["Qui était Morvahn ?","orv3b"],["Es-tu prisonnier de ce cercle ?","orv3c"],["À plus tard.",""]]],
"orv3a":["Trois Éclats. L'Aube dort au Fort d'Ombrecime, au-delà de la gorge. Le Zénith, dans la crypte sous le cimetière. Le Crépuscule, sur l'îlot du lac. Quand un chemin est coupé, demande-toi toujours s'il l'était hier.",[["Merci.",""]]],
"orv3b":["Mon meilleur élève. Sa fille était malade, et les médecins lui donnaient une heure. Il a construit une machine pour que cette heure ne finisse pas. Elle n'a jamais fini. Voilà tout le malheur de Valombre.",[["Et sa fille ?","orv3d"],["Je vois.",""]]],
"orv3c":["Le cercle est une horloge, et j'en suis l'aiguille arrêtée. Si la Grande Horloge repart, je repartirai avec elle. J'ai cent vingt-neuf ans de retard sur ma propre fin. Ne fais pas cette tête : ça commence à faire long.",[["Je ferai ce qu'il faut.",""]]],
"orv3d":["Elle s'appelait Élia. Elle est quelque part dans cette heure-là, ni morte ni guérie. Garde ce nom. Le jour venu, il pèsera plus lourd que tous tes sorts.",[["Élia. Je m'en souviendrai.","","","flag:elia"]]],
"orv4":["La Montre est entière. Je l'entends d'ici : trois battements, un seul cœur. Le portail s'ouvrira au Présent, au milieu des pierres. Derrière, il n'y a ni hier ni demain. Prépare-toi bien.",[["Je suis prêt.","","","q:m5:1"],["Je reviendrai.",""]]],
"orv5":["Tu entends ? Le vent a repris là où il s'était arrêté. Merci. Va voir le lever du jour, il est à toi.",[["Adieu, Maître.",""]]],
# --- Aldric
"ald1":["Halte. Ce manteau, cette canne… encore un mage. J'espère que tu vaux mieux que celui du Fort.",[["Je viens de la part d'Orvane.","ald1a"],["Que se passe-t-il au Fort ?","ald1b"]]],
"ald1a":["Le vieux du cercle ? Il m'a dit un jour que ma petite-fille aurait mes yeux. Je n'ai pas encore d'enfant. Bon. Je t'écoute.",[["Je cherche trois Éclats d'Heure.","ald1c"]]],
"ald1b":["Morvahn y a installé son atelier. Depuis, les coqs chantent à minuit et ma montre recule. Il a fait fermer la porte : même moi, capitaine de Valombre, je reste dehors.",[["Je cherche trois Éclats d'Heure.","ald1c"]]],
"ald1c":["Ses éclats de verre qui brillent ? Il en a caché un dans la cour du Fort. Ses adeptes ont porté le deuxième à la crypte, sous le cimetière. Le troisième, ils l'ont emmené en barque sur l'îlot, puis ils ont brûlé la barque.",[["Comment entrer au Fort ?","ald1d"],["Et l'îlot ?","ald1e"]]],
"ald1d":["Par la porte ? Impossible, trois barres de fer, et l'ordre de tirer. Il faudrait attendre qu'elle tombe en poussière. Le pont, lui, est solide : mon père l'a bâti.",[["Et l'îlot ?","ald1e"],["Attendre… c'est une idée.","","","m3"]]],
"ald1e":["L'eau du lac est mauvaise, aucun nageur n'en revient. Parle à Maela, la guérisseuse. Elle connaît chaque plante de la rive, et les plantes en savent long.",[["Merci, capitaine.","","","m3"]]],
"ald2":["Je monte la garde. Contre quoi, je l'ignore, et c'est bien ce qui m'inquiète.",[["Des nouvelles du Fort ?","ald2a"],["Bonne garde.",""]]],
"ald2a":["Les lumières y brûlent jour et nuit. Si tu trouves un moyen d'entrer, frappe fort. Son portier est une montagne, mais l'orage lui fait peur : trop de fer sur le dos.",[["C'est noté.",""]]],
"ald3":["Le ciel est redevenu un ciel. Je ne sais pas ce que tu as fait, mage, mais à Valombre, ta table est mise jusqu'à la fin des temps.",[["Merci, capitaine.",""]]],
# --- Hugo
"hug1":["Six brebis en trois nuits. Et pas une goutte de sang par terre. Ce ne sont pas des loups, ça : ce sont des trous en forme de loup.",[["Je m'en occupe.","","","q:s1:0"],["Bonne chance.",""]]],
"hug2":["Ils rôdent vers le Bois-Creux, à l'ouest. Ils craignent le feu, à ce qu'on dit.",[["J'y retourne.",""]]],
"hug3":["Le troupeau a dormi cette nuit. Moi aussi, d'ailleurs. Prends ça, je le gardais pour le mariage de ma sœur, mais elle comprendra.",[["Prends soin d'elles.","","","done:s1"]]],
"hug4":["Regarde-les brouter. On dirait qu'il ne s'est jamais rien passé.",[["Bonne journée, Hugo.",""]]],
# --- Maela
"mae1":["Entre, entre, mais ne touche pas au bocal bleu. Ni au vert. Tu es pâle : tu voyages dans le mauvais sens, toi.",[["Comment atteindre l'îlot du lac ?","mae1a","m3c0"],["Tu as besoin d'aide ?","mae2","s2n"],["Montre-moi tes remèdes.","","","shop:maela"],["Je voudrais utiliser ton chaudron.","","","alchimie"],["Le Bois-Creux m'inquiète.","mae5","s5n"],["C'est fait, le Bois-Creux est calme.","mae6","s5d"],["Voici tes chélidoines.","mae3","s2d"],["Au revoir.",""]]],
"mae1a":["À la nage, tu mourras. En barque, il n'y en a plus. Mais… tiens. C'est un gland du Vieux Chêne. Planté sur la Rive du Saule, il penchera vers la lumière, au-dessus de l'eau. Il lui faudra seulement un petit siècle.",[["J'ai justement un siècle devant moi.","","","graine"]]],
"mae2":["Toujours. Il me faut cinq chélidoines : des fleurs jaunes, dans les prés à l'ouest du village. Ma réserve est vide, et la fièvre n'attend pas.",[["Je te les rapporte.","","","q:s2:0"],["Pas maintenant.",""]]],
"mae3":["Elles sont magnifiques. Je vais t'apprendre à en tirer quelque chose : deux fleurs, une ortie, et du respect. Le chaudron est à toi quand tu veux.",[["Merci, Maela.","","","done:s2"]]],
"mae5":["Un gardien y dort, plus vieux que les pierres. Dans mon temps, il est paisible. Dans le tien… si Morvahn a pris ses hivers, il ne lui reste que la colère. Libère-le. Le feu lui fera moins mal que l'attente.",[["Je vais le trouver, au Présent.","","","q:s5:0"],["Il me faut du temps.",""]]],
"mae6":["Alors il se repose. J'irai poser des fleurs au pied des arbres. Prends ceci, c'est le moins que la forêt te doive.",[["Qu'il dorme bien.","","","done:s5"]]],
# --- Brann
"bra1":["Si c'est pour un fer à cheval, reviens demain. Si c'est pour parler, pousse le soufflet en même temps.",[["J'ai les trois Éclats d'Heure.","bra4","m4"],["Tu as l'air contrarié.","bra2","s3n"],["J'ai retrouvé ton marteau.","bra3","s3d"],["Je veux renforcer mon bâton.","","","forge"],["Montre-moi ta marchandise.","","","shop:brann"],["À bientôt.",""]]],
"bra2":["J'ai laissé tomber mon marteau dans la carrière, ce matin, et l'éboulement l'a avalé. Celui de mon grand-père. Il faudrait cent ans pour déblayer.",[["Cent ans, ça se trouve.","","","q:s3:0"],["Désolé pour toi.",""]]],
"bra3":["C'est… oui. Mais la terre sur le manche est sèche comme du vieux pain. Où l'as-tu… Non. Ne me dis rien. Je préfère bien dormir.",[["Sage décision.","","","done:s3"]]],
"bra4":["Par le feu… Ils se cherchent, regarde, ils vibrent. Tiens la Montre à plat sur l'enclume. Je vais frapper trois fois : à l'aube, à midi, au soir. Et ne cligne pas des yeux.",[["Vas-y, frappe.","","","reforge"]]],
"bra5":["Elle bat. J'ai fait des épées pour des rois, et rien de tout ça n'arrive à la cheville de cette petite chose. Retourne voir le vieux du cercle. Et reviens vivant : je veux savoir la fin.",[["Merci, Brann.",""]]],
# --- Odile
"odi1":["Bienvenue à la Clef d'Or. La soupe est chaude, les lits sont propres, et les histoires sont offertes.",[["Tu as une histoire pour moi ?","odi2","s4n"],["J'ai une réponse pour toi.","odi3","s4d"],["Je voudrais manger un morceau.","","","shop:odile"],["Une chambre jusqu'au matin (10 pièces).","","or10","dormir"],["Merci, Odile.",""]]],
"odi2":["J'en ai une qui n'est pas finie. J'ai écrit cette lettre à celle qui tiendra l'auberge dans cent ans. C'est idiot, je sais. Mais toi, tu as des bottes couvertes d'une poussière que je ne connais pas.",[["Je lui porterai.","","","lettre"],["Garde-la encore un peu.",""]]],
"odi3":["Cette écriture… c'est la mienne. Plus vieille. « Tu n'as pas eu la vie que tu attendais, tu en as eu une meilleure. Et rallume la lampe de l'entrée, quelqu'un la cherche encore. » … Excuse-moi. C'est la fumée.",[["Il n'y a pas de fumée.","","","done:s4"]]],
# --- Fantôme
"fan1":["Tu as fait craquer la troisième marche. Elle a toujours craqué. … Tu portes une lettre.",[["Elle est pour toi, je crois.","fan2","","","l4"]]],
"fan2":["« À celle qui tient la Clef d'Or. » Oh. Je me souviens d'avoir écrit ça. J'avais oublié que j'avais espéré. Attends, j'ai une réponse. Je l'ai gardée tout ce temps sans savoir pour qui.",[["Je la lui donnerai.","","","reponse"]]],
"fan3":["La lampe de l'entrée est allumée. Tu la vois, toi aussi ?",[["Je la vois.",""]]],
# --- Silvère
"sil1":["Tiens, encore toi ! Ou bien c'est la première fois ? Avec les gens comme toi, je m'y perds. Silvère : articles de voyage, d'hier et d'aujourd'hui.",[["Montre-moi tes articles.","","","shop:silvere"],["Je t'ai vu dans l'autre époque.","sil2"],["Bonne route.",""]]],
"sil2":["Impossible. Ou alors j'ai un excellent emplacement. Tu achètes, ou tu philosophes ? Les deux, c'est plus cher.",[["Montre-moi tes articles.","","","shop:silvere"],["Je philosophe.",""]]],
# --- Lise, Tomas
"lis1":["Tu sais faire apparaître du feu ? Pour de vrai ? … Moi, je sais siffler avec un brin d'herbe. On est quittes.",[["On est quittes.",""]]],
"tom1":["Le clocher retarde. Puis il avance. L'horloger dit que c'est l'humidité. Moi je dis que l'humidité a bon dos.",[["Je le crois aussi.",""]]],
# --- Morvahn
"mor1":["Tu as marché longtemps pour arriver à l'heure exacte où je t'attendais. Assieds-toi. Ici, rien ne finit : ni la faim, ni la peur, ni ma fille.",[["Il y a cent ans de cris derrière cette porte.","mor2"],["Élia ne voudrait pas ça.","mor3","elia"],["Rends-leur le Temps.","mor2"]]],
"mor2":["Des cris, oui. Mais aucun n'est le dernier. Tu appelles ça de la cruauté ? J'appelle ça un sursis.",[["Alors je l'arrête ici.","","","combat"]]],
"mor3":["… Où as-tu entendu ce nom ? Non. Elle dort. Elle dort, et tant que mon heure dure, elle se réveillera. Tu ne toucheras pas à cette horloge !",[["Laisse-la partir, Morvahn.","","","combat"]]],
"fin":["La Grande Horloge s'est arrêtée sur la dernière seconde. Morvahn est à genoux. Il ne regarde pas ton bâton, il regarde les aiguilles. « S'il te plaît. Pas sans lui dire au revoir. »",[["Relancer le Temps. Le siècle volé s'écoulera d'un coup.","","","fin:1"],["Briser l'Horloge. Les deux âges resteront ouverts, et toi leur gardien.","","","fin:2"]]]}
static func entry(who:String)->String:
	var g:=Game
	match who:
		"orvane":
			if g.flag("fin"): return "orv5"
			if g.stage("m1")==2: return "orv1"
			if g.stage("m1")==4: return "orv2"
			if g.stage("m5")==0: return "orv4"
			return "orv3"
		"aldric": return "ald3" if g.flag("fin") else "ald1" if g.stage("m2")==0 else "ald2"
		"hugo": return ("hug1" if not g.quests.has("s1") else "hug4" if g.done("s1") else "hug3" if g.stage("s1")==1 else "hug2")
		"maela": return "mae1"
		"brann": return "bra5" if g.done("m4") and not g.flag("bra5") else "bra1"
		"odile": return "odi1"
		"fantome": return "fan1" if g.stage("s4")==0 else "fan3"
		"silvere": return "sil1"
		"lise": return "lis1"
		"tomas": return "tom1"
	return "lis1"
static func cond(c:String)->bool:
	var g:=Game
	match c:
		"": return true
		"m3c0": return g.stage("m3c")==0
		"s2n": return not g.quests.has("s2")
		"s2d": return g.stage("s2")==1
		"s5n": return not g.quests.has("s5") and g.quests.has("m3a")
		"s5d": return g.stage("s5")==1
		"m4": return g.stage("m4")==0
		"s3n": return not g.quests.has("s3")
		"s3d": return g.stage("s3")==1
		"s4n": return not g.quests.has("s4")
		"s4d": return g.stage("s4")==1
		"or10": return g.gold>=10
		"elia": return g.flag("elia")
	return true
