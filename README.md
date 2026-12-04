# Analyse du profil sociodémographique des étudiants Data – OpenClassrooms

Ce projet a été réalisé dans le cadre de ma formation de Data Analyst chez OpenClassrooms.
L’objectif est d’étudier l’évolution du profil sociodémographique des étudiants inscrits aux parcours
Data entre 2022 et 2025, puis de comparer ces résultats avec la population française à partir des données de l’INSEE.

Le projet porte principalement sur la mise en place d’un pipeline de transformation fiable, documenté
 et reproductible avec dbt et Snowflake.


## Objectifs de l’analyse
L’analyse vise à décrire le profil sociodémographique des étudiants des parcours Data entre 2022 et 2025,
à partir de trois dimensions : l’âge, le genre et la région de résidence.
Les résultats sont comparés aux données de population de l’INSEE afin de contextualiser les effectifs observés.

Les indicateurs retenus sont les effectifs, la répartition par genre et le taux d’étudiants pour 100 000 habitants.


## Données utilisées
Le projet s’appuie sur deux sources de données :
- Les données internes OpenClassrooms : elles contiennent les informations déclarées par les étudiants,
notamment l’année de début du parcours, la classe d’âge, le genre et la région de résidence.
- Les estimations de population de l’INSEE : elles fournissent la population par région, sexe et classe d’âge,
au 1er janvier de chaque année.

Les données brutes sont conservées sans modification.
Les transformations sont réalisées dans dbt, afin de garantir la traçabilité et la reproductibilité des traitements.


## Sources
- **Données internes OpenClassrooms** : fichier `dataset.csv`, fourni dans le cadre de la mission.
Il contient les informations déclarées par les étudiants
(année de début du parcours, classe d’âge, genre, région de résidence).

- **Estimations de population de l’INSEE** :
[Estimation de population par région, sexe et âge quinquennal - Années 1975 à 2026](https://www.insee.fr/fr/statistiques/8721456)
  Le classeur source utilisé est `estim-pop-nreg-sexe-aq-1975-2026.xlsx`.
  Les années 2022 à 2025 ont été sélectionnées à l’aide de R, puis importées dans Snowflake sous la forme d’un fichier CSV.
  La préparation et les transformations des données ont ensuite été réalisées dans dbt.


## Périmètre d’analyse
Le périmètre retenu comprend :
- Les 12 régions de France métropolitaine, hors Corse.
- Le regroupement DROM, qui correspond aux départements et régions d’outre-mer.

La Corse est exclue du périmètre car elle est absente des données OPC disponibles et n’appartient pas
au regroupement DROM ; son ajout avec un effectif nul ne refléterait pas une mesure réelle de couverture.

Les données de population sont limitées aux personnes de 20 ans et plus,
car les données OPC ne couvrent pas les classes d’âge inférieures.
Les classes d’âge sont harmonisées par tranches de 5 ans, et les classes à partir de 60 ans sont regroupées.

Les noms de territoires sont harmonisés entre les deux sources :
- `DOM` (INSEE) devient `DROM` ;
- `Centre-Val de Loire` devient `Centre-Val-de-Loire`.

Les étudiants dont le genre n’est pas renseigné sont conservés dans les données de staging,
mais ne sont pas inclus dans les analyses comparant les femmes et les hommes.
Cette absence n’a pas été interprétée, car sa cause n’est pas connue.


## Organisation du projet
Le projet est organisé selon les couches suivantes :

- `sources.yml` : déclaration des sources de données dans Snowflake.
- `staging` : modèles qui standardisent les données brutes, sans appliquer le périmètre d’analyse.
- `intermediate` : modèles qui appliquent les filtres de périmètre et harmonisent les libellés entre les deux sources.
- `marts` : table d’analyse finale, qui croise les effectifs OPC et les populations INSEE.
- `analyses` : requêtes SQL produisant les indicateurs présentés dans le support de restitution.
- `tests` : contrôles de qualité sur le grain et l’unicité des données.

La table finale `mart_analyse_opc_insee` contient une ligne par année, territoire et classe d’âge.
Elle permet de calculer les effectifs OPC, les populations INSEE et les taux pour 100 000 habitants.


## Protection des données (RGPD)
Dans ce projet, le jeu de données OpenClassrooms est fictif et partagé pour être évalué.
Le projet applique tout de même le principe de minimisation :
- l'identifiant utilisateur est conservé uniquement dans la couche `staging`, pour contrôler l'unicité ;
- à partir de la couche `intermediate`, les données sont agrégées ;
- la table finale `mart_analyse_opc_insee` et le CSV exporté ne contiennent aucun identifiant individuel.

En situation réelle, seul le CSV issu de la table finale serait diffusé.
Les données brutes et le staging restent dans l'entrepôt Snowflake : il s'agit donc de minimisation
dans les livrables, et non d'une anonymisation de l'ensemble de l'entrepôt.


## Reproduction du projet
1. Préparer le CSV INSEE avec le script R `extraction_insee.R` du dossier `data_sources/scripts`.
   Le classeur INSEE d'origine est dans `data_sources/data/raw` et le CSV produit dans `data_sources/data/extract`.
   Le fichier `.here` fixe la racine des chemins utilisés par le package `here`.
2. Récupérer le fichier `dataset.csv` fourni par OpenClassrooms. Il n'est pas publié dans ce dépôt public.
3. Importer les deux CSV dans le schéma `RAW` de Snowflake : tables `STUDENTS_RAW` et `INSEE_POPULATION_RAW`.
4. Configurer la connexion Snowflake dans dbt.
5. Lancer `dbt deps`, puis `dbt build`.


## Analyses réalisées
Trois analyses ont été réalisées :

1. **Taux d’étudiants pour 100 000 habitants, par année et classe d’âge** :
cette analyse permet de suivre l’évolution du profil d’âge des étudiants.
2. **Répartition entre les femmes et les hommes, par année** :
cette analyse compare la part des femmes et des hommes parmi les étudiants OPC avec celle observée
dans la population INSEE.
3. **Effectifs et taux pour 100 000 habitants, par territoire et année** :
cette analyse permet de comparer la répartition géographique des étudiants avec la population de chaque territoire.


## Pistes d’approfondissement
Plusieurs analyses croisées pourraient compléter cette étude :

- Croiser le genre et la région, afin d’identifier les territoires où la sous-représentation
des femmes est la plus marquée.
- Croiser la classe d’âge et la région, afin d’adapter l’offre de formation aux profils dominants de chaque territoire.
- Suivre l’évolution de la part de femmes par région, afin de mesurer l’effet d’éventuelles actions
de mixité dans le temps.

Je n'ai pas réalisé ces analyses dans le cadre de ce projet, mais elles constituent des pistes pertinentes
pour aller plus loin dans l'interprétation du jeu de données.


## Limites
- Les effectifs OPC correspondent à des débuts de parcours, et non à des étudiants uniques.
 Un même étudiant peut donc apparaître plusieurs fois s’il a commencé plusieurs parcours.
- Les informations d’âge et de région sont déclarées au moment du début du parcours et ne sont pas mises à jour
 lors des débuts de parcours suivants.
 Un même étudiant peut donc apparaître avec les mêmes caractéristiques sociodémographiques,
 même si celles-ci ont évolué dans le temps.
- Les données OPC ne permettent pas de distinguer deux débuts de parcours identiques réalisés la même année
 par le même étudiant.
- Les valeurs de genre non renseignées sont conservées dans les données de staging, mais exclues des analyses par genre.
- La Corse est absente des données OPC disponibles et n’est donc pas incluse dans le périmètre d’analyse.
- Les données INSEE sont des estimations de population, et non un recensement exhaustif.


## Outils utilisés
- Snowflake : entrepôt de données.
- dbt Cloud : transformation, tests et documentation du pipeline.
- R : sélection des années dans le classeur INSEE et conversion du fichier Excel en CSV, 
car Snowflake n’accepte pas les fichiers XLSX pour l’importation directe.
- Git et GitHub : versionnage et partage du projet.


## Livrables
- Un pipeline dbt documenté et reproductible.
- Un fichier CSV, `P08_donnees_analyse_opc_insee.csv`, obtenu à partir de la table finale `mart_analyse_opc_insee` (468 lignes, 3 401 débuts de parcours au total).
- Un support de présentation synthétisant la méthodologie, les indicateurs choisis et les analyses réalisées.
