import '../models/cycle.dart';
import '../models/piece_theatre.dart';
import '../models/award.dart';
import '../models/experience.dart';
import '../models/formation.dart';

class PortfolioContent {
  static const String authorName = "GNARO Essoham";
  static const String authorImageUrl = "https://images.unsplash.com/photo-1531123897727-8f129e1688ce?q=80&w=1000";

  // Biographie et Démarche
  static const String biography = """
Biographie — Un parcours de résilience

Cette trajectoire atypique confère à sa plume une liberté farouche, capable de naviguer entre le réalisme social le plus âpre et une poésie métaphysique qui transcende les frontières. Très tôt, cette nécessité d’écrire s’est doublée d’un impératif d’agir. Elle a donc investi le théâtre comme un outil de transformation sociale, en accompagnant les nouvelles générations dans la reconquête de leur parole par le biais d’ateliers d’écriture animés pour le jeune public à travers le dispositif “texte à lire au jeu”. 

Cet engagement sur le terrain a nourri sa sensibilité pour les thématiques de l'enfance brisée, de la condition féminine face aux carcans ancestraux et des silences politiques qui étouffent les cités. Pour elle, le théâtre est une urgence vitale, un acte de résistance contre l'asphyxie des consciences. Aujourd'hui, son rayonnement dépasse les frontières togolaises pour s'imposer sur les scènes internationales. Lauréate et finaliste de prix prestigieux, elle demeure cette voix singulière qui refuse les faux-semblants. 

Son théâtre ne se contente pas de raconter des histoires ; il dissèque les mécaniques de l’oppression pour y déceler, même dans l’ombre la plus épaisse ainsi que l’éclat d’une splendeur reconquise. Son parcours est celui d’une femme qui a appris à transformer chaque cicatrice en une ligne de dialogue, dans le but de faire de sa résilience le manifeste d’une dramaturgie panafricaine moderne.
""";

  static const String vision = """
Au-delà du spectacle, ma vision artistique s'ancre dans la conviction que l'art est un levier de transformation sociale. Mon travail explore les zones d'ombre de notre société, cherchant à donner une voix aux sans-voix et à transformer le silence en un dialogue constructif. Chaque mise en scène est une invitation à la réflexion, un pont jeté entre les cultures et une exploration de la condition humaine dans toute sa complexité.
""";

  // Les Cycles Dramatiques et leurs Œuvres
  static const List<Cycle> cycles = [
    Cycle(
      id: "cycle_1",
      title: "Le sang et la terre",
      description: "Ce cycle est une immersion dans les récits de terre et de sang, là où l'histoire se heurte à la mémoire des hommes. C'est une quête de vérité dans les sillons d'un passé qui ne veut pas mourir.",
      pieces: [
        PieceTheatre(
          id: "piece_1",
          title: "La saison des tombes ouvertes",
          summary: "Au cœur de la vie conjugale, la violence faite à l'épouse reproduit les logiques prédatrices qui gouvernent l'État. La sentence de l'oncle Rigobert — « le propriétaire veut son dividende » — résume cette vision où la femme n'est plus qu'un instrument destiné à servir le statut de son mari.",
          imageUrl: "https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?q=80&w=1000",
          extract: """ZOBÉ : Femme, épouse, potiche par ennui ! Entêtement d'une tribu, vie en libation. Sacrifiées de la première heure, mortier qui scelle les fondations de vos palais, nous sommes. Reines de la vallée des rois, parées d'or pour mieux être étouffées sous le poids des sarcophages, nous sommes. Compagnes de Toutankhamon, jetées vivantes dans l'ombre du maître pour qu'il ne manque de rien dans son sommeil de poussière, nous sommes. Vestales de Rome, dont on surveille le feu et la vertu sous peine de nous voir enterrées sous la roche si la flamme vacille, nous sommes. Nous sommes les Sati d'Inde, veuves poussées sur le bûcher crépitant du mari, parce qu'une femme sans propriétaire n'est qu'une cendre jetée au vent. Nous sommes les esclaves de la ceinture de chasteté, dont la clé pend à la ceinture d'un homme qui joue aux dés le prix de notre honneur. Butin des guerres, repos des guerriers, monnaie d'échange entre deux chefs qui se serrent la main par-dessus nos corps dévastés. Terre arable labourée jusqu'à l'épuisement des sols, sans jamais nous demander si nous avons soif de pluie ou d'absence, nous sommes. Un bout de femme, un bout de sein, un bout de vulve pour une limonade. Un bout de terre, convoitise éternelle.

(Elle se fige et se recompose maladroitement, la main à la gorge.) Je ne vous attendais pas avant onze heures. J’espère que vous n’avez eu aucun mal à trouver notre magnifique villa de trois étages, entièrement carrelée du sol au plafond. Elle fait la fierté de mon époux. (Courte pause) Soit dit en passant, c’est bien que vous soyez si bien parés. Cela démontre votre désir de nous faire honneur à moi et mon époux. Soyez donc les bienvenus. Entrez, entrez ! Ne restez pas sur le seuil de ma pudeur, c'est très mal élevé. Vous prendrez bien un petit rafraîchissement ? Un cocktail « Amnésie-Liqueur » ? C'est la spécialité de la maison. Le secret, c’est de le boire cul-sec pour ne pas sentir l'arrière-goût de merde.

(Elle va au bar et se sert un verre) Pour l’occasion, je me suis dit que je pouvais faire un petit effort dans le choix de ma toilette. De mon langage aussi. J’ai ouï dire que le rouge était à la mode cette saison, surtout en traînées sur le sol de la cuisine ou en bouquets sur les cuisses. C'est très printanier, vous ne trouvez pas ? Le printemps des peuples, le printemps des corps, le printemps des morts… Dans tous les cas, ça finit toujours par une bonne couche d'humus humain pour fertiliser les sols.

Tout ça me fait penser à Tania, ma cousine germaine. À chaque fois que mon époux et moi la recevons, elle lui demande, quand je quitte la table pour aller chercher le dessert : « Mais enfin, comment fais-tu pour la supporter ? Depuis son retour, elle n’est plus la même. Tu restes avec elle alors que je suis là, prête à prendre soin de toi. » Et je réponds toujours avec le même sourire à chaque fois que je les surprends (courte pause) par inadvertance : « je m'entraîne à être aussi attrayante que possible pour le garder ». (Elle part d’un fou rire) Vous comprenez la vanne ? Un territoire attrayant, c'est fait pour attiser la convoitise des mécréants.

(Elle reprend un air sérieux) Un corps de femme aussi, apparemment. On entre par effraction, on plante son drapeau, on pille les ressources, et on repart en oubliant de fermer la porte. C'est ce qu'on appelle la « libre circulation des fluides ». Très libéral comme concept, je vous le concède. (Pause. Elle boit, avale de travers et essaie de se reprendre) Tiendrais-je jusqu’à l’heure du dîner ? Suspens ! (Elle part d’un fou rire incontrôlable avant de s’arrêter tant bien que mal) Est-ce vrai que le silence est d’or ? Je demande ça parce que moi, je suis une mine à ciel ouvert. Je suis riche de mots et de maux, M.A.U.X., à en crever.

Bon, j’avoue que je ne m’emmerde plus à garder pour moi ce qui me ronge. Alors, que ceux qui ne supportent pas que je vide mon sac sous le toit de mon généreux mari aillent porter plainte pour je ne sais quel motif. Ils en trouveront bien un. En attendant que mon époux nous rejoigne, je vous propose un jeu de mot. (Pause) En langage non gênant, comment appelle-t-on un pays au sein duquel la population est décimée par la guerre ? Personne n’a la réponse ? Vous faites les timides ou quoi ? Oh, on est entre nous ! Bon, je me lance. On appelle ça un pays en crise. Et... une femme qui hurle sous l’emprise de son agresseur ? Personne ? Ok ! On appelle ça une femme hystérique.""",
        ),
        PieceTheatre(
          id: "piece_2",
          title: "Donan n'aura pas la canne",
          summary: "Drame sur la légitimité féminine face aux lois de l'héritage. Donan défie ses frères et la coutume pour prouver que le sang de son père et sa force de travail valent toutes les traditions patriarcales. (texte jeune public)",
          imageUrl: "https://images.unsplash.com/photo-1533105079780-92b9be482077?q=80&w=1000",
          extract: """Donan – Hangbê !
Hangbê – Quoi ? 
Donan  – Je te signale que je suis votre grande sœur !
Hangbê – Oui. À ce qu’il parait.
Donan – Alors tu changes de ton quand tu t’adresses à moi.
Hangbê – Ahan ? C’est le discours que tu comptes tenir ? dire à tout le monde que je te manque de respect ? Tout ce que je dis, c’est que nous avons d’autres choses à faire.
Donan – D’autres choses comme quoi ?
Sodjinè – Comme le partage des champs de… (Hangbê pince son petit fère) Aich mais pourquoi me pinces-tu ? N’est–elle pas l’ainée ?
Donan – Le partage des champs ? à quel moment a-t-il été question de partage ? Ces terres nous appartiennent à tous
Hangbê –Il veut dire que nous devons nous charger de la récolte. C’est bientôt la saison des récoltes.""",
        ),
      ],
    ),
    Cycle(
      id: "cycle_2",
      title: "Masques et vérités",
      description: "Dans ce cycle, le théâtre explore les faux-semblants et les identités fragmentées. C'est une plongée au cœur des apparences, là où le masque devient le seul visage possible dans une société en quête de repères.",
      pieces: [
        PieceTheatre(
          id: "piece_3",
          title: "La Belle et les Bêtes",
          summary: "Une critique incisive de l'hypocrisie sociale où les personnages portent des masques pour dissimuler leur avidité.",
          imageUrl: "https://images.unsplash.com/photo-1507676184212-d03ab07a01bf?q=80&w=1000",
          extract: """Le crieur– À ce qu'il paraît, le cœur a ses raisons que la raison ignore...moi j'ajoute " ou pas " 

Je sais bien pourquoi vous êtes venus, ce soir. Ce que vous attendez en me regardant si fixement, c’est que je vous mente. Par exemple, que je vous dise que l'amour c'est beau, qu'un mariage c'est fait pour durer à jamais, que vos conjoints vous aimeront toute la vie comme au premier jour. (Il bâille) Désolé, c’est Non ! ça ne marche pas comme ça ! 

Mais soyons honnétez, l'amitié, c'est un peu comme un marché aux puces. On y trouve de tout : des trésors cachés, des babioles inutiles et parfois même des objets volés. Et puis, il y a l'amour ! Ah, l'amour... C'est un peu comme un investissement à haut risque. Vous mettez votre cœur dans un panier, en espérant qu’il se transformera en omelette brouillée et vous vous retrouvez avec une compote. Mais une compote ? qui raffole de ce truc ? 

Revenons à nos mots et tons : mariage rime avec quoi à votre avis ? Eh bien pour moi il rime avec intérêt. Moi j'en connais un rayon sur le sujet ! Les questions d'union entre deux personnes, je pourrais vous en parler encore et encore jusqu'à en perdre haleine. Ce n'est et ça ne sera qu'une histoire d'intérêt. Rassurez-vous je n’aime pas les gens pour l'argent mais si une personne ne m'apporte rien, ça ne sert à rien pour moi de rester avec elle, surtout en amour.""",
        ),
        PieceTheatre(
          id: "piece_4",
          title: "Quand maman n’est pas là",
          summary: "frère et sœur franchissent les limites fixées par leur mère. Leurs jeux, d'abord innocents, les confrontent peu à peu à la vérité, à la faute et à leurs responsabilités.",
          imageUrl: "https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?q=80&w=1000",
          extract: """Kossi — C’est toujours toi, à chaque fois qu’on s’amuse un peu, tu fais toujours des choses-bizarres.
Djeneba — Ah qu’est-ce que moi j’ai fait ?!
Kossi — Maintenant quand maman va nous demander des explications qu’est-ce que nous allons dire ?
Djeneba — Est-ce qu’on est obligé de dire la vérité ? on va juste dire que tu es tombé alors que nous étions assis tranquillement sur ce tabouret.
Kossi — C’est quel mensonge bizarre ça ? même moi je n’y croirais pas.
Djeneba — D’accord, alors on va lui dire que c’est Atcholo le chien qui t’a mordu.
Kossi — Elle est nulle cette excuse ! et où sont les traces de morsure ?
Djeneba — Moi je veux juste t’aider hein. Si tu es si malin que ça, trouve alors une meilleure histoire qu’on lui racontera.
Kossi — Tu connais maman non ? Elle va sûrement nous transformer en purée de patate douce.
Djeneba (en riant) — Mais non. Peut-être qu’elle va nous donner juste une petite claque… ou deux… ou vingt fessées. Aich ! nos fesses vont devenir toute roouuuuge.
Kossi — Continue à blaguer, tu sais bien que nous sommes dans le même panier !
Djeneba — Oui le panier !
Kossi — Quoi le panier ?
Djeneba — il peut nous donner des idées. Attends je vais le chercher.
Djeneba reviens avec le panier et le pose devant Kossi.
Djeneba — Bon voilà, on peut dire que c'est cette chaussette.
Kossi — quoi la chaussette ?
Djeneba — Tu diras à maman que tu voulais mettre ta chaussette, et paf, tu es tombé du tabouret.
Kossi — Toujours pas assez bon comme mensonge.
Djeneba — Dans ce cas, tu n’as qu’à dire qu’un pigeon t’a foncé dessus et que tu es tombé en voulant t’enfuir.
Kossi (fronce les sourcils) — Et pourquoi un pigeon ferait ça ?
Djeneba (sérieux) — Parce que tu as une tête qui ressemble à un gros morceau de pain ! (fou rire)
Kossi (la frappe sur l'épaule) — C'est toi le pain, espèce de baguette moisie !
Djeneba (se frotte l’épaule) — Ouuuh, tu veux te battre maintenant ?
Elle retrousse sa manche et serre les deux points ; Kossi se remet à pleurer.
Djeneba — Tu pleures encore ? arrête de pleurer sinon je te laisse te débrouiller seul. Essuie tes larmes. C’est fait ? (Court silence) disons à maman qu’un fantôme t'a tiré la jambe pendant que tu faisais la sieste.
Kossi (exaspéré) — Mais les fantômes ne sortent que la nuit non ?
Djeneba— Pourquoi aucune des excuses que je trouve ne te plait ?
Kossi— (lance un regard furieux à sa sœur) Si tu voulais vraiment m'aider, tu n’aurais pas paniqué en descendant de l’échelle.
(Ils commencent à se chamailler mais s'arrêtent en entendant un bruit venant de la porte. Ils se figent.)
Kossi (chuchote) — C’est maman ?""",
        ),
      ],
    ),
    Cycle(
      id: "cycle_3",
      title: "Mémoire et absences",
      description: "Ce cycle traite de la persistance du souvenir et de l'impact des absences sur le présent. Il explore comment les manques et les silences façonnent notre identité et notre rapport au monde, entre nostalgie et nécessité de reconstruction.",
      pieces: [
        PieceTheatre(
          id: "piece_5",
          title: "Le poids des ombres",
          summary: "Veuve d'un homme devenu figure politique, Makiadi se heurte à une mémoire collective qui refuse de lui rendre sa propre existence. Le récit met en lumière les féminicides et le traumatisme des femmes ayant donné naissance à des enfants morts-nés.",
          imageUrl: "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?q=80&w=1000",
          extract: """« Il y a quelqu’un. Qui es là ? Kimia ? c’est toi ? (Silence) Qui es-tu ? tu as mes yeux, ma bouche, mes mains. Serais-tu… (elle tombe à genoux et lui fait l’akazehe) oh bébé, petite enfant ! comment m’as-tu retrouvé ? J’ai prié, si tu savais. J’ai supplié pour voir ce jour. Viens, entres, ne reste pas dehors. Mi casa es u casa. (rires ) maman a appris Espagnol. Je reviens. (Elle disparaît puis reviens avec un seau d’eau) Voici un peu d’eau pour te désaltérer et te laver les pieds. (court silence) Comment a été le voyage jusquici ? Je suis contente que tu m’aies retrouvé. Dieu sait combien de cimetières j’ai fait dans l’espoir de trouver ta tombe. En as-tu au moins une ? Dis-moi qu'ils ne t'ont pas jetée dans la fosse commune ? Qu'au moins, ils t'ont enveloppée dans un pagne blanc ? Tu aimes les chips de bananes ? j’en ai. Tu as sûrement un petit creux après ce long voyage. Suis-je bête ! Tu es mort-née, tu n’as pas appris à manger (sanglots). Il y a quelque chose qui sent non ? Un instant, bébé. (Elle allume l’ampoule.) Mais… c’est quoi cette odeur de putréfaction qui te suit ? C’est ainsi que sentent les enfants ensevelis sans avoir été lavés ? Prends ma peau si la tienne a pourri trop vite. Tu n’en veux pas ? Ok, essuie- toi rapidement avec la chemise posée sur le canapé. C’est celle de ton père. (Grésillement d’une ampoule) Pardon chérie, tu ne veux pas que je le désigne ainsi ? dans ce cas je vais l’appeler par son prénom. Ça te va ? (lumière) très bien ! Viens donc par ici, olala mon utérus a fait vraiment un bon travail. (Un bruit de casserole se fait entendre) Fais moins de bruit ! Tu risques de réveiller les voisins. Ils sont toujours à l’affut du moindre bruit provenant dici. Ils veulent s’assurer que je me comporte comme il faut. Comme la veuve d’un homme aussi important que Kimia… »""",
        ),
        PieceTheatre(
          id: "piece_6",
          title: "Ma puce à moi, ma pute le pouvoir",
          summary: "Pandore croit conquérir le pouvoir ; il en devient le prisonnier. Une fable politique où le désir de régner dévore jusqu'à l'humanité de celui qui s'y abandonne.",
          imageUrl: "https://images.unsplash.com/photo-1550684848-fac1c5b4e853?q=80&w=1000",
          extract: """J1 : Poussez ! Mais faites de la place voyons ! Elle est morte ?
J2 : Que lui est-il arrivé ?
J1 : Ces ratés ne l'ont point ratée. Ils lui ont ratatiné la cervelle tel un rat d’égout pris au piège d'une ratière. La voilà qui reste là, raide et ruminant sa perte sans l’ombre d’un remède. Voilà donc une femme martyrisée !
J2 : Martyrisée dites-vous ? Rien ne prouve qu’elle ait fait partie des manifestants. Toutefois nous pouvons dire qu’elle a été matraquée. Qu'elle en arrive à l'étape de martyre dépendra de nous je pense. Vous savez quoi faire.
J1 : Mais bien-sûr. Les amis, sortez vos téléphones. Allez allez lancez des lives, taguez qui vous pouvez. Taguez tous vos amis. Tapotez, partagez. (silence) Et après ?
J2 : On attend
J1 : On n'appelle pas les secours ?
J2 : Pourquoi faire ? Elle est morte.
J1 : Oui mais qui appelle-t-on dans ces cas de figure ?
J2 : Les pompiers.
J1 : Les médecins. Médecin après la mort. Si l’expression existe c’est qu’il y a une raison n’est-ce pas ?
J2 : Mais non. C’est soit les pompiers, soit sa famille
J1 : Vous les connaissez ?
J2 : Non
J1 : Dans ce cas, les légistes. Je pense qu’ils sont aussi des médecins. En quelque sorte.
J2 : Les légistes ? Il y en a ici ?
J1 : Je n'en sais fichtrement rien.
J2 : Dans ce cas, attendons ! À force de taguer, de partager et de liker, l'opinion internationale en sera informée. Elle au moins saura quoi faire.
J1 : Et si elle était occupée ailleurs ?
J2 : Bah non voyons ! Elle est omniprésente
J1 : Mais non, l’opinion internationale ne s’intéresse pas à nous. Nous sommes pauvres et invisibles. La situation sous nos cieux ne produit pas assez de morts pour émouvoir. Et n’oubliez pas de préciser que nous n’avons pas le bon décor, pas les bons visages, pas le bon récit. Notre malheur n’est ni exportable ni exploitable.  Comme le dirait l’autre, il ne passe pas bien à l’écran. Par contre, il existe certaines souffrances de peuples utiles. Voilà le mot. Utile. Et celles-là, l’opinion ne peut s’empêcher de les remarquer. Elles sont trop flagrantes, trop sanglantes, trop irrésistibles.
J2 : Utile à qui ?
J1 : Suivez ou j’arrête de vous dicter ce qu’il faut penser. Tenez par exemple, l’opinion n’a pas découvert le printemps arabe. Elle l’a flairé, elle l’a attisé quand ça larrangedait, elle l’a refroidi quand ça devenait incontrôlable et fort heureusement, elle l’a sanctionné au bon moment. Parce que là-bas, il y avait des enjeux. Des enjeux qui se chiffrent en dollars.  Il y avait de quoi gagner, de quoi perdre. Nous, nous n’avons même pas ce luxe. Et puisque nous ne faisons pas trembler leurs banques, nous pouvons crever.
J2 : C’est donc pour cette raison que les pompiers regardent la fumée de loin et concluent que nos cris, nos peurs, nos divagations ne sont pas prioritaires ?
J1 : Vous avez tout compris. Mais rassurez-vous, on nous dira plus tard que c’était compliqué. Qu’il fallait vérifier et attendre d’avoir des preuves. Avez-vous connaissance d’un principe que les occidentaux nomment, avec une certaine tendresse, « l’intérêt national »?
J2 : Qu’est-ce ?
J1 : Une façon élégante de dire que chacun défend d’abord ses propres fesses. Mais revenons à nos moutons…""",
        ),
        PieceTheatre(
          id: "piece_7",
          title: "Mbiga, Mbiga, l’enfant rêve de paix",
          summary: "Mbiga se cache après que des coups de feu ont retenti à travers tout le village. Alors qu’il sort la tête de chez lui des jours plus tard, il tombe nez à nez avec un enfant-soldat qui a son âge. Leur conversation fait surgir ce que les conflits armés arrachent à l'enfance et les choix qu'ils imposent bien trop tôt. (texte jeune public)",
          imageUrl: "https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=1000",
          extract: "MBIGA : Pourquoi tu tiens ce fusil ? Il est plus lourd que toi. Est-ce que tu te souviens encore du goût des mangues sucrées de la saison des pluies ? Ou est-ce que le fer a remplacé tout ce qu'il y avait de doux en toi ? (Silence) Je n'ai pas peur de ton arme, j'ai peur de ce qu'ils ont fait de tes mains.",
        ),
      ],
    ),
  ];

  // Palmarès
  static const List<Award> awards = [
    Award(
      id: "award_1",
      title: "Finaliste Prix RFI Théâtre",
      year: "2023 & 2026",
      description: "Une consécration internationale qui salue la puissance métaphorique de ses textes et leur portée universelle au sein de la francophonie.",
    ),
    Award(
      id: "award_2",
      title: "Lauréat Prix Prosper Kompaoré",
      year: "2024",
      description: "Cette distinction souligne l'excellence de son travail et sa capacité à renouveler les formes esthétiques du théâtre africain.",
    ),
  ];

  // Expériences Professionnelles
  static const List<Experience> experiences = [
    Experience(
      id: "exp_1",
      title: "Dramaturge en Résidence",
      organization: "Théâtre National du Burkina",
      period: "2021 - Présent",
      description: "Accompagnement à l'écriture et direction d'ateliers dramatiques.",
    ),
    Experience(
      id: "exp_2",
      title: "Autrice Invitée",
      organization: "Festival d'Avignon",
      period: "2023",
      description: "Lecture publique et table ronde sur le théâtre de résistance.",
    ),
  ];

  // Formations
  static const List<Formation> training = [
    Formation(
      id: "form_1",
      date: "Avril 2025",
      title: "Atelier d'écriture dramatique",
      trainer: "Sophie Bovy",
    ),
    Formation(
      id: "form_2",
      date: "Novembre 2024",
      title: "Atelier d'écriture dramatique",
      trainer: "Martin Bellemare",
    ),
    Formation(
      id: "form_3",
      date: "Juillet 2024",
      title: "Atelier d'écriture dramatique jeune public, texte à lire au jeu",
      trainer: "Jeanne Diama et Maddy Sanfo",
    ),
    Formation(
      id: "form_4",
      date: "Novembre 2023",
      title: "Formation en techniques d'édition",
      trainer: "Botswana",
    ),
    Formation(
      id: "form_5",
      date: "2019",
      title: "Formation en écriture narrative, Goethe-Institut Lomé",
      trainer: "Edwige René-Dro",
    ),
  ];
}
