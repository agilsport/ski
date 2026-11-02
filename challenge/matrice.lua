-- Matrices / Challenges et Combinés pour skiFFS
dofile('./edition/functionPG.lua')

function AfficheVersion()
	local filename = app.GetPath()..app.GetPathSeparator()..'challenge'..app.GetPathSeparator()..'Matrice_versions.rtf';
	app.LaunchDefaultEditor(filename);
end

function AfficheAide()
	local filename = app.GetPath()..app.GetPathSeparator()..'challenge'..app.GetPathSeparator()..'Matrice_Aide.rtf';
	app.LaunchDefaultEditor(filename);
end

function CreateXMLLayerPerso(xml_layers)
	local utf8 = true;
	local doc_layer = xmlDocument.Create();
	local nodeRoot = xmlNode.Create(nil, xmlNodeType.ELEMENT_NODE, "layers");
	if doc_layer:SetRoot(nodeRoot) == false then
		return;
	end
	if not nodeRoot then
		return;
	end
	doc_layer:SaveFile(xml_layers);
	doc_layer:Delete();

end


-- Event Timer
function OnTimer()
	if matrice.action == 'close' then
		matrice.dialog:EndModal();
	end
	matrice.timer:Stop();
	if dlgOK then
		dlgOK:Close();
	end
end	

function TimerDialogInit(label)
	local texte = 'Sauvegarde des paramètres';
	if label then
		texte = label;
	end
	dlgOK = wnd.CreateDialog(
		{
		width = 400,
		height = 200,
		x = (matrice.dlgPosit.width/ 2) - 250,
		y = 150,
		label='Sauvegarde des paramètres / calculs', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgOK:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	
		node_name = 'root/panel', 			
		node_attr = 'name', 				
		node_value = 'sauveok' 		
	});
	dlgOK:GetWindowName('lbl_sauveok'):SetLabel(texte);
	dlgOK:Show();
end

function DeuxPlusGrands(tab)
    if #tab < 2 then
        return nil; -- "La table doit contenir au moins deux éléments"
    end

    local max1, max2 = -math.huge, -math.huge

    for _, v in ipairs(tab.Ptsrun) do
        if v > max1 then
            max2 = max1
            max1 = v
        elseif v > max2 then
            max2 = v
        end
    end

    return max1, max2;
end

-- Exemple d'utilisation
-- local suite = {3, 1, 9, 7, 4, 10, 2}
-- local plusGrand, secondPlusGrand = DeuxPlusGrands(suite)

function BuildClassementListe(liste,indexclassement)	
	-- construction des tables de classement. 
	-- idx = 0 pour le filtre par points, on éliminera les points < ou > aux paramètres
	-- idx = 1 pour l'impression des points de la liste 1 et idx = 2 pour l'impression des points de la liste 2	
	-- idx = 3 pour l'analyse des performances 
	-- les points seront lus dans la fonction GetPtsListe() par recherche du Code_coureur dans la table
	local cmd = '';
	if matrice.comboEntite == 'FIS' then
		if matrice.comboActivite == 'ALP' then
			cmd = "Select cou.Code_coureur, 0 Est_critere, cou.Code_nation Nation, cou.Code_comite Comite, CONCAT(cou.Nom, ' ',cou.Prenom) Identite,  DATE_FORMAT(cou.Naissance,'%Y') An, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Pts_last_discipline, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Clt_last_discipline, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Pts_SL, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Clt_SL, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IAGS') Pts_GS, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IAGS') Clt_GS, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Pts_Technique, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Clt_technique, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASG') Pts_SG, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASG') Clt_SG, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IADH') Pts_DH, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IADH') Clt_DH, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Pts_vitesse, "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = '-1' AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='IASL') Clt_vitesse "..
					"FROM Coureur cou "..
					"Where cou.Code_coureur In(Select Code_coureur From Resultat Where Code_evenement In("..matrice.Evenement_selection.."))" 	
		end
	else
		if matrice.comboActivite == 'ALP' then
			cmd = "Select cou.Code_coureur, 0 Est_critere, cou.Code_nation Nation, cou.Code_comite Comite, CONCAT(cou.Nom, ' ',cou.Prenom) Identite,  DATE_FORMAT(cou.Naissance,'%Y') An, "..
						"(Select Pts From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='FAU') Pts_liste , "..
						"(Select Clt From Classement_coureur cla1 WHERE cla1.Code_coureur = cou.Code_coureur AND cla1.Code_liste = "..liste.." AND cla1.Type_classement='FAU') Clt_liste "..
						"FROM Coureur cou "..
						"Where cou.Code_coureur In(Select Code_coureur From Resultat Where Code_evenement In("..matrice.Evenement_selection.."))" 	
		end
	end
	tClassement_Liste = base:TableLoad(cmd);
	if tClassement_Liste:GetNbRows() == 0 then
		app.GetAuiFrame():MessageBox(
			"Voulez n'avez pas encore chargé la liste "..liste.." !! ", 
			"Information !!!",
			msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
			);
		return;
	else
		if indexclassement == 0 then
			tClassement_Liste0 = tClassement_Liste:Copy();
			ReplaceTableEnvironnement(tClassement_Liste0, '_Classement_Liste0');
		elseif indexclassement == 1 then
			tClassement_Liste1 = tClassement_Liste:Copy();
			ReplaceTableEnvironnement(tClassement_Liste1, '_Classement_Liste1');
		elseif indexclassement == 2 then
			tClassement_Liste2 = tClassement_Liste:Copy();
			ReplaceTableEnvironnement(tClassement_Liste2, '_Classement_Liste2');
		elseif indexclassement == 3 then
			tClassement_Liste3 = tClassement_Liste:Copy();
			ReplaceTableEnvironnement(tClassement_Liste3, '_Classement_Liste3');
		end
	end
end

function BuildFilterSupport()	-- filtre additionnel des coureurs avec inclusion ou exclusion du classement en cas d'appartenance à la course 1 ou 2 de Evenement_support
	if matrice.support_inclusion > 0 then
		local cmd = 'Select * From Resultat Where Code_evenement = '..matrice.support_inclusion;
		local inclusion = "$(Code_coureur):In('-1'";
		base:TableLoad(tResultat, cmd);
		for i = 0, tResultat:GetNbRows() -1 do
			inclusion = inclusion..",'"..tResultat:GetCell('Code_coureur', i).."'";
		end
		inclusion = inclusion..')';
		tMatrice_Ranking:Filter(inclusion, true);
	end
	if matrice.support_exclusion > 0 then
		local tCode_exclusion = {};
		local cmd = 'Select * From Resultat Where Code_evenement = '..math.abs(matrice.support_exclusion).." And Sexe = '"..matrice.comboSexe.."'";
		base:TableLoad(tResultat, cmd);
		-- tResultat:Snapshot('Resultat.db3');
		for i = tResultat:GetNbRows() -1, 0, -1 do
			local code_coureur = tResultat:GetCell('Code_coureur', i);
			tCode_exclusion[code_coureur] = {};
		end
		for i = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
			local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', i);
			if type(tCode_exclusion[code_coureur]) == 'table' then
				tMatrice_Ranking:RemoveRowAt(i);
			end			
		end
	end
	if matrice.support_flaguer > 0 then
		local tCode_flaguer = {};
		local cmd = 'Select * From Resultat Where Code_evenement = '..math.abs(matrice.support_exclusion).." And Sexe = '"..matrice.comboSexe.."'";
		base:TableLoad(tResultat, cmd);
		for i = tResultat:GetNbRows() -1, 0, -1 do
			local code_coureur = tResultat:GetCell('Code_coureur', i);
			tCode_flaguer[code_coureur] = {};
		end
		for i = 0, tMatrice_Ranking:GetNbRows() -1 do
			local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', i);
			if type(tCode_flaguer[code_coureur]) == 'table' then
				local identite = '** '..tMatrice_Ranking:GetCell('Identite', i)
				tMatrice_Ranking:SetCell('Identite', i, identite);
			end			
		end
	end
end

function BuildGrilles_Point_Place()		-- Création de la table Grille_Point_Place selon l'activité
	local cmd = "Select * From Grille_Point_Place Where Code_activite = 'CHA-CMB'";
	if matrice.comboActivite == 'BIATH' then
		cmd = cmd.." And Code Like 'BIAT%'";
	elseif matrice.comboActivite == 'FOND' then
		cmd = cmd.." And (Code Like 'NOR%' or Code Like 'MARSKIT')";
	else
		cmd = cmd.." And Code Like 'FIS%'";
	end
	cmd = cmd.." And Code_Saison = '"..matrice.Saison.."' Order By Ordre";
	base:TableLoad(tGrille_Point_Place, cmd);
	matrice.comboGrille = matrice.comboGrille or tGrille_Point_Place:GetCell('Libelle', 0);
	assert(tGrille_Point_Place ~= nil);
end

function ChargeDisciplines()	-- charge les disciplines de l'activité pour la saison de la matrice.
	local cmd = "Select * From Discipline Where Code_activite = '"..matrice.comboActivite.."' And Code_entite = '"..matrice.comboEntite.."' And Code_saison = '"..matrice.Saison.."' And Code IN('CS','SL','CR','GS','GS1','SG','DH','SC') ORDER BY Facteur_f";;
	base:TableLoad(tDiscipline, cmd);
	if matrice.debug == true then
		adv.Alert("ChargeDisciplines, Discipline:Snapshot('Discipline.db3')");
		tDiscipline:Snapshot('Discipline.db3');
	end
end

function GetValue(cle, defaultValue)	-- Lecture d'une valeur dans la table Evenement_Matrice avec lecture d'une valeur par défaut dans le XML et retour de la valeur lue ou de la valeur par défaut
	local valretour = defaultValue;
	if matrice.code_evenement > 0 then
		local r = tEvenement_Matrice:GetIndexRow('Cle', cle);
		if r >= 0 then
			valretour = tEvenement_Matrice:GetCell('Valeur', r)
		else
			local nodecle = doc:FindFirst('root/defaults/'..cle);
			if nodecle then
				valretour = nodecle:GetNodeContent();
			end
		end
	end
	return valretour;
end

function GetValueNumber(cle, defaultValue)
	local valeur = tonumber(GetValue(cle, defaultValue)) or 0;
	if valeur == math.floor(valeur) then	-- on retourne une valeur entière si on a zéro après la virgule
		valeur = math.floor(valeur);
	end
	return valeur;
end

function GetValueCombiSaut(cle)
	local nodecle = doc:FindFirst('root/combisaut/'..cle);	-- on va chercher les valeurs par défaut des variables du Combi Saut
	return nodecle:GetNodeContent();
end

function OnChangecomboBloc(rowcourse)	-- lors du changement de bloc pour une course
	local bloc = tonumber(dlgVisuCoursex:GetWindowName('numBloc'):GetValue());
	matrice.course[(rowcourse+1)].bloc = bloc;
	matrice.course[(rowcourse+1)].coef_course = matrice['coefDefautCourseBloc'..bloc];
	matrice.course[(rowcourse+1)].coef_manche = matrice['coefDefautMancheBloc'..bloc];
	-- tMatrice_Courses:SetCell('Bloc', rowcourse, bloc);
	AfficheCoefCoursex(rowcourse);
	SetEnableControldlgConfiguration();
end

function OnChangecomboClassement();		-- en cas de changement du contenu du combo comboListe1Classement si on imprime les points de la liste n°1
	-- dlgFiltrePoint:GetWindowName('comboListe0Classement'):Clear();
	-- dlgFiltrePoint:GetWindowName('comboListe0'):Clear();
	local typeclassement = 'FAU';
	if matrice.comboActivite == 'ALP' then
		if matrice.comboEntite == "FIS" then
			typeclassement = 'IAU';
		end
	end
	local cmd = "Select * From Liste Where Seasoncode = "..matrice.Saison.." and Type_classement = '"..typeclassement.."'";
	base:TableLoad(tListe, cmd);
	tListe:OrderBy('Code_liste');
	for i = 0, tListe:GetNbRows()-1 do
		dlgFiltrePoint:GetWindowName('comboListe0'):Append(tListe:GetCell('Code_liste', i));
	end
	dlgFiltrePoint:GetWindowName('comboListe0'):SetValue(matrice.comboListe0);
end

function OnChangecomboEntite()
	matrice.comboEntite = dlgConfig:GetWindowName('comboEntite'):GetValue();
	BuildRegroupement();
	SetEnableControldlgConfiguration();
end


function OnChangecomboPrendreBlocx(bloc)	-- en cas de changement dans les points à prendre pour les courses du bloc x
	bloc = bloc or 1;
	matrice['comboPrendreBloc'..bloc] = dlgConfig:GetWindowName('comboPrendreBloc'..bloc):GetValue();
	dlgConfig:GetWindowName('coefPourcentageMaxiBloc'..bloc):SetValue(matrice['coefPourcentageMaxiBloc'..bloc]);
	
	if string.find(matrice.comboTypePoint, 'place') then
		matrice.comboGrille = matrice.comboGrille or 'Point Place Coupe du Monde FIS';
		matrice['coefDefautCourseBloc'..bloc] = tonumber(matrice['coefDefautCourseBloc'..bloc]) or 100;
		matrice['coefDefautMancheBloc'..bloc] = tonumber(matrice['coefDefautMancheBloc'..bloc]) or 100;
		matrice['coefPourcentageMaxiBloc'..bloc] = tonumber(matrice['coefPourcentageMaxiBloc'..bloc]) or 0;
		dlgConfig:GetWindowName('comboGrille'):SetValue(matrice.comboGrille);
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc'..bloc):SetValue(matrice['coefPourcentageMaxiBloc'..bloc]);
		if string.find(matrice['comboPrendreBloc'..bloc], 'à') or string.find(matrice['comboPrendreBloc'..bloc], 'Idem') then
			dlgConfig:GetWindowName('coefDefautCourseBloc'..bloc):SetValue('100')
			dlgConfig:GetWindowName('coefDefautMancheBloc'..bloc):SetValue('100')
		else
			dlgConfig:GetWindowName('coefDefautCourseBloc'..bloc):SetValue(matrice['coefDefautCourseBloc'..bloc]);
			if string.find(dlgConfig:GetWindowName('comboPrendreBloc'..bloc):GetValue(), 'général') then
				dlgConfig:GetWindowName('coefDefautMancheBloc'..bloc):SetValue('');
			else
				dlgConfig:GetWindowName('coefDefautMancheBloc'..bloc):SetValue(matrice['coefDefautMancheBloc'..bloc]);
			end
		end
	else
		dlgConfig:GetWindowName('coefDefautCourseBloc'..bloc):SetValue('');
		dlgConfig:GetWindowName('coefDefautMancheBloc'..bloc):SetValue('');
	end
	SetEnableControldlgConfiguration();
end

function OnChangecomboSexe()
	matrice.comboSexe = dlgConfig:GetWindowName('comboSexe'):GetValue();
	BuildRegroupement();
end

function OnChangecomboTpsDuDernier()
	matrice.comboTpsDuDernier = dlgConfig:GetWindowName('comboTpsDuDernier'):GetValue();
	if matrice.comboTpsDuDernier == 'Non' then
		matrice.numMalusAbdDsq = 0;
		matrice.numMalusAbs = 0;
		dlgConfig:GetWindowName('numMalusAbdDsq'):SetValue('');
		dlgConfig:GetWindowName('numMalusAbs'):SetValue('');
	end
	SetEnableControldlgConfiguration();
end

function OnChangecomboTypePoint(valeur)		-- selon le contenu du contrôle comboTypePoint
	dlgConfig:GetWindowName('comboPrendreBloc1'):Clear();
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("1.Classement général");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("2.Classement à la manche");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("3.Idem plus le classement général");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("4.Deux meilleures manches sur x");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("7.Meilleure manche de la course");
	dlgConfig:GetWindowName('comboPrendreBloc1'):SetSelection(0);
	dlgConfig:GetWindowName('comboPrendreBloc2'):Clear();
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("1.Classement général");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("2.Classement à la manche");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("3.Idem plus le classement général");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("4.Deux meilleures manches sur x");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("7.Meilleure manche de la course");
	dlgConfig:GetWindowName('comboPrendreBloc2'):SetSelection(0);
	dlgConfig:GetWindowName('coefPourcentageMaxiBloc1'):SetValue(matrice.coefPourcentageMaxiBloc1);
	if string.find(matrice.comboTypePoint, 'place') then
		if not matrice.comboGrille then
			BuildGrilles_Point_Place();
			dlgConfig:GetWindowName('comboGrille'):Clear();
			for i = 0, tGrille_Point_Place:GetNbRows() -1 do
				dlgConfig:GetWindowName('comboGrille'):Append(tGrille_Point_Place:GetCell("Libelle", i));
			end
			dlgConfig:GetWindowName('comboGrille'):SetSelection(0)
		end
		matrice.coefDefautCourseBloc1 = tonumber(matrice.coefDefautCourseBloc1) or 100;
		matrice.coefDefautMancheBloc1 = tonumber(matrice.coefDefautMancheBloc1) or 50;
		dlgConfig:GetWindowName('comboPrendreBloc1'):Append("4.Général PLUS meilleur+e manche");
		dlgConfig:GetWindowName('comboPrendreBloc1'):Append("5.Général OU meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc1'):Append("7.Meilleure manche de la course");
		dlgConfig:GetWindowName('comboPrendreBloc2'):Append("4.Général PLUS meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc2'):Append("5.Général OU meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc2'):Append("7.Meilleure manche de la course");
		dlgConfig:GetWindowName('comboPrendreBloc1'):SetValue(matrice.comboPrendreBloc1);
		dlgConfig:GetWindowName('coefDefautCourseBloc1'):SetValue(matrice.coefDefautCourseBloc1);
		dlgConfig:GetWindowName('coefDefautMancheBloc1'):SetValue(matrice.coefDefautMancheBloc1);
		dlgConfig:GetWindowName('numPtsMini'):SetValue(matrice.numPtsMini);
		if matrice.numPtsMaxi < 9999 then
			dlgConfig:GetWindowName('numPtsMaxi'):SetValue('');
		end
		if matrice.bloc2 == true then
			matrice.coefDefautCourseBloc2 = tonumber(matrice.coefDefautCourseBloc2) or 100;
			matrice.coefDefautMancheBloc2 = tonumber(matrice.coefDefautMancheBloc2) or 0;
			dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):SetValue(matrice.coefPourcentageMaxiBloc2);
			dlgConfig:GetWindowName('comboPrendreBloc2'):SetValue(matrice.comboPrendreBloc2);
			dlgConfig:GetWindowName('coefDefautCourseBloc2'):SetValue(matrice.coefDefautCourseBloc2);
			dlgConfig:GetWindowName('coefDefautMancheBloc2'):SetValue(matrice.coefDefautMancheBloc2);
		end
	else
		dlgConfig:GetWindowName('comboGarderInfQuota'):SetValue('Oui');
		matrice.comboGarderInfQuota = 'Oui';
		dlgConfig:GetWindowName('coefDefautCourseBloc1'):SetValue('100');
		dlgConfig:GetWindowName('coefDefautMancheBloc1'):SetValue('100');
		if matrice.numPtsMaxi < 9999 then
			dlgConfig:GetWindowName('numPtsMaxi'):SetValue(matrice.numPtsMaxi);
		end
		dlgConfig:GetWindowName('numPtsMini'):SetValue('');
	end 
	SetDatadlgConfiguration();
	SetEnableControldlgConfiguration();
end

function OnChangenumMinimumArrivee()
	local lng = dlgConfig:GetWindowName('numMinimumArrivee'):GetValue():len();
	if lng == 0 then
		dlgConfig:GetWindowName('coefReduction'):SetValue('');
		dlgConfig:GetWindowName('coefReduction'):Enable(false);
	else
		dlgConfig:GetWindowName('coefReduction'):Enable(true);
	end
end

function SetRankingBody()
	for idxcourse = 1, tMatrice_Courses:GetNbRows() do
		local bloc = tMatrice_Courses:GetCellInt('Bloc', idxcourse-1);
		local best_time = 0;
		local tps_maxi = 0;
		local diff_maxi = 0;
		local last_time = 0;
		local last_clt = 0;
		local participation = 0;
		if tMatrice_Courses:GetCell('Code_discipline', idxcourse-1) ~= 'CS' then
			local nombre_de_manche = tMatrice_Courses:GetCellInt('Nombre_de_manche', idxcourse-1);
			local colclt = 'Clt'..idxcourse;
			local coltps = 'Tps'..idxcourse;
			tMatrice_Ranking:SetRanking(colclt, coltps);
			best_time = tMatrice_Ranking:GetCellInt(coltps, 0);
			tMatrice_Courses:SetCell('Best_time', idxcourse-1, best_time);
			if matrice['coefPourcentageMaxiBloc'..bloc] and  matrice['coefPourcentageMaxiBloc'..bloc] > 0 then
				diff_maxi = math.ceil(best_time * matrice['coefPourcentageMaxiBloc'..bloc] * 0.01);
				tps_maxi = best_time + diff_maxi;
			end
			for row = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
				last_clt = tMatrice_Ranking:GetCellInt(colclt, row);
				if last_clt > 0 then
					last_time = tMatrice_Ranking:GetCellInt(coltps, row);
					break;
				end
			end					
			tMatrice_Courses:SetCell('Tps_maxi', idxcourse-1, tps_maxi);
			tMatrice_Courses:SetCell('Tps_maxi', idxcourse-1, tps_maxi);
			tMatrice_Courses:SetCell('Diff_maxi', idxcourse-1, diff_maxi);
			tMatrice_Courses:SetCell('Last_clt', idxcourse-1, last_clt);
			tMatrice_Courses:SetCell('Last_time', idxcourse-1, last_time);		
			for idxrun = 1, nombre_de_manche do
				best_time = 0;
				diff_maxi = 0;
				tps_maxi = 0;
				last_time = 0;
				last_clt = 0;
				colclt = 'Clt'..idxcourse..'_run'..idxrun;
				coltps = 'Tps'..idxcourse..'_run'..idxrun;
				tMatrice_Ranking:OrderBy(coltps);
				tMatrice_Ranking:SetRanking(colclt, coltps);
				best_time = tMatrice_Ranking:GetCellInt('Tps'..idxcourse..'_run'..idxrun, 0);
				tMatrice_Courses:SetCell('Best_time_m'..idxrun, idxcourse-1 , best_time);
				if matrice['coefPourcentageMaxiBloc'..bloc] and  matrice['coefPourcentageMaxiBloc'..bloc] > 0 then
					diff_maxi = math.ceil(best_time * matrice['coefPourcentageMaxiBloc'..bloc] * 0.01);
					tps_maxi = best_time + diff_maxi;
				end
				
				for row = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
					last_clt = tMatrice_Ranking:GetCellInt(colclt, row);
					if last_clt > 0 then
						last_time = tMatrice_Ranking:GetCellInt(coltps, row);
						break;
					end
				end
				tMatrice_Courses:SetCell('Best_time_m'..idxrun, idxcourse-1, best_time);
				tMatrice_Courses:SetCell('Diff_maxi_m'..idxrun, idxcourse-1, diff_maxi);
				tMatrice_Courses:SetCell('Tps_maxi_m'..idxrun, idxcourse-1, tps_maxi);
				tMatrice_Courses:SetCell('Last_time_m'..idxrun, idxcourse-1, last_time);
				tMatrice_Courses:SetCell('Last_clt_m'..idxrun, idxcourse-1, last_clt);
			end
		end
	end
	if matrice.debug == true then
		adv.Alert("SetRankingBody - tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_setrankingbody.db3')");
		tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_setrankingbody.db3');
		adv.Alert("SetRankingBody - tMatrice_Courses:Snapshot('tMatrice_Courses_apres_setrankingbody.db3')");
		tMatrice_Courses:Snapshot('tMatrice_Courses_apres_setrankingbody.db3');
	end
end

function CreateMatriceRanking(indice_filtrage)	-- création de la table tMatrice_Ranking sans tenir compte des filtres avec tous les coureurs inscrits aux courses de la matrice
	BuildTableRanking(indice_filtrage);
	tMatrice_Ranking:OrderBy('Code_coureur');
	-- application du filtre de FilterConcurrentDialog
	-- ex de matrice.Cle_filtrage = $(Groupe):In('ER')
	
	-- vérifier les courses support. On retourne tMatrice_Ranking filtrée le cas échéant
	BuildFilterSupport()
	
	-- tMatrice_Ranking ne contient que les bons coureurs
	-- tMatrice_Ranking:Snapshot('tMatrice_Ranking.db3');
end			

function GetPtsCourse(idxcourse, tps, best, facteur_f)		-- application de la formule de calcul
	local pts = ((tps / best) - 1) * facteur_f;
	pts = Round(pts, 2);
	return pts;
end

function GetPointPlace(clt, grille)
	assert(grille ~= nil);
	-- for k,v in pairs(grille) do
		-- adv.Alert('Key '..k..'='..tostring(v));
		-- if type(v) == 'table' then
			-- for i,j in pairs(v) do
				-- adv.Alert('Key '..i..'='..tostring(j));
				-- if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == 'FIS6191024' then
					-- adv.Alert('type de '..i..' = '..type(j));
				-- end
			-- end
		-- end
		-- adv.Alert('\n');
	-- end
	clt = tonumber(clt) or 0;
	if clt <= 0 then
		return 0;
	end
	for i = 1, #grille do
		if clt == grille[i].Place then
			return grille[i].Point;
		end
	end
	if grille[#grille] == 9999 then
		return grille[#grille].Point;
	else
		return 0;
	end
end

function GetPtsListe(Code_coureur, index, row)
	local r = -1;
	tClassement_Listex = base:GetTable('_Classement_Liste'..index);
	r = tClassement_Listex:GetIndexRow('Code_coureur', Code_coureur);
	local clt = {};
	local pts = {};
	if r and r >= 0 then		-- on trouve le coureur
		r = tClassement_Listex:GetIndexRow('Code_coureur', Code_coureur);
		if matrice.comboEntite == 'FIS' then
			pts.last_discipline = tClassement_Listex:GetCellDouble('Pts_'..matrice.last_discipline, r, 999.99);
			clt.last_discipline = tClassement_Listex:GetCellInt('Clt_'..matrice.last_discipline, r, 999999);
			pts.SL = tClassement_Listex:GetCellDouble('Pts_SL', r, 999.99);
			pts.GS = tClassement_Listex:GetCellDouble('Pts_GS', r, 999.99);
			pts.SG = tClassement_Listex:GetCellDouble('Pts_SG', r, 999.99);
			pts.DH = tClassement_Listex:GetCellDouble('Pts_DH', r, 999.99);
			pts.mini = math.min(pts.SL, pts.GS, pts.SG, pts.DH);
			if index == 0 and matrice.comboListe0:len() > 1 then
				if string.find(matrice.comboListe0Classement, 'Slalom') then
					pts.last_discipline = pts.SL;
				elseif string.find(matrice.comboListe0Classement, 'Geant') then
					pts.last_discipline = pts.GS;
				elseif string.find(matrice.comboListe0Classement, 'Super') then
					pts.last_discipline = pts.SG;
				elseif string.find(matrice.comboListe0Classement, 'Descente') then
					pts.last_discipline = pts.DH;
				else
					pts.mini = math.min(pts.SL, pts.GS, pts.SG, pts.DH);
					pts.last_discipline = pts.mini;
				end
			end
			tMatrice_Ranking:SetCell('Pts_last_discipline', row, pts.mini);
			clt.SL = tClassement_Listex:GetCellInt('Clt_SL', r, 999999);
			clt.GS = tClassement_Listex:GetCellInt('Clt_GS', r, 999999);
			clt.SG = tClassement_Listex:GetCellInt('Clt_SG', r, 999999);
			clt.DH = tClassement_Listex:GetCellInt('Clt_DH', r, 999999);
			if clt.SL < 999999 then
				tMatrice_Ranking:SetCell('Pts_SL', row, pts.SL);
				tMatrice_Ranking:SetCell('Clt_SL', row, clt.SL);
			end
			if clt.GS < 999999 then
				tMatrice_Ranking:SetCell('Pts_GS', row, pts.GS);
				tMatrice_Ranking:SetCell('Clt_GS', row, clt.GS);
			end
			if clt.SG < 999999 then
				tMatrice_Ranking:SetCell('Pts_SG', row, pts.SG);
				tMatrice_Ranking:SetCell('Clt_SG', row, clt.SG);
			end
			if clt.DH < 999999 then
				tMatrice_Ranking:SetCell('Pts_DH', row, pts.DH);
				tMatrice_Ranking:SetCell('Clt_DH', row, clt.DH);
			end
			if clt.SL < clt.GS then
				clt.technique = clt.SL;
				pts.technique = pts.SL;
			else
				clt.technique = clt.GS;
				pts.technique = pts.GS;
			end			
			if clt.SG < clt.DH then
				clt.vitesse = clt.SG;
				pts.vitesse = pts.SG;
			else
				clt.vitesse = clt.DH;
				pts.vitesse = pts.DH;
			end			
			if index < 3 then
				if matrice.comboListePrimaute == 'aux points' then
					if pts.SL < pts.GS then
						clt.technique = clt.SL;
						pts.technique = pts.SL;
					else
						clt.technique = clt.GS;
						pts.technique = pts.GS;
					end			
					if pts.SG < pts.DH then
						clt.vitesse = clt.SG;
						pts.vitesse = pts.SG;
					else
						clt.vitesse = clt.DH;
						pts.vitesse = pts.DH;
					end			
				end
			end
			if clt.technique < 999999 then
				tMatrice_Ranking:SetCell('Pts_technique', row, pts.technique);
				tMatrice_Ranking:SetCell('Clt_technique', row, clt.technique);
			end
			if clt.vitesse < 999999 then
				tMatrice_Ranking:SetCell('Pts_vitesse', row, pts.vitesse);
				tMatrice_Ranking:SetCell('Clt_vitesse', row, clt.vitesse);
			end
			if matrice['comboListe'..index] and matrice['comboListe'..index..'Classement'] then
				if matrice['comboListe'..index..'Classement']:len() > 4 then
					if string.find(matrice['comboListe'..index..'Classement'], 'Technique') then
						clt['liste'..index] = clt.technique;
						pts['liste'..index] = pts.technique;
					else
						clt['liste'..index] = clt.vitesse;
						pts['liste'..index] = pts.vitesse;
					end
				else
					local suffixe = matrice['comboListe'..index..'Classement']:sub(-2);		-- IADH -> DH
					clt['liste'..index] = clt[suffixe];
					pts['liste'..index] = pts[suffixe];
				end
			end
			if index == 1 or index == 2 then
				if clt['liste'..index] < 999999 then
					tMatrice_Ranking:SetCell('Clt_liste'..index, row, clt['liste'..index]);
					tMatrice_Ranking:SetCell('Pts_liste'..index, row, pts['liste'..index]);
				end
			else
				if index == 3 then
					pts.last_discipline = pts[matrice.analyseGaucheDiscipline]
					clt.last_discipline = clt[matrice.analyseGaucheDiscipline]
				end
				tMatrice_Ranking:SetCell('Pts_inscription', row, pts.last_discipline); 
				tMatrice_Ranking:SetCell('Clt_inscription', row, clt.last_discipline); 
			end
			if clt.last_discipline < 999999 then
				tMatrice_Ranking:SetCell('Pts_last_discipline', row, pts.last_discipline);
				tMatrice_Ranking:SetCell('Clt_last_discipline', row, clt.last_discipline);
			end
		else
			pts = tClassement_Listex:GetCellDouble('Pts_liste', r, 255);
			clt = tClassement_Listex:GetCellInt('Clt_liste', r, nil);
			tMatrice_Ranking:SetCell('Pts_last_discipline', row, pts);
			tMatrice_Ranking:SetCell('Clt_last_discipline', row, clt);
			tMatrice_Ranking:SetCell('Pts_liste'..index, row, pts);
			tMatrice_Ranking:SetCell('Clt_liste'..index, row, clt);
			tMatrice_Ranking:SetCell('Pts_inscription', row, pts); 
			tMatrice_Ranking:SetCell('Clt_inscription', row, clt); 
		end
	end
end

function SetPtsTotalCourse(idxcourse, idxcoureur);	-- calcule et enregistre les points totaux d'une course en fonction du type de points à prendre en compte (général, général ou meilleure manche etc.)
	if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
		adv.Alert('\n On entre dans SetPtsTotalCourse, matrice.course['..idxcourse..'].Prendre = '..matrice.course[idxcourse].Prendre);
	end
	if matrice.course[idxcourse].Discipline == 'CS' then
		return raceData.PtsTotal;
	end

	local bestrun = raceData.Bestrun;
	local bestrunmaxi = 1;
	local bestclt = raceData.Bestclt;
	local bestpts = raceData.Bestpts;
	-- if matrice.course[idxcourse].Nombre_de_manche == 1 then
		-- raceData.Bestpts = 0;
	-- end
	ptscourse = 0;
	if matrice.course[idxcourse].Bloc < 2 then 
		ptscourse = ptscourse + matrice.numPtsPresence;
	end
	local bloc = matrice.course[idxcourse].Bloc;
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Meilleure manche de la course"
	if string.find(matrice.course[idxcourse].Prendre, '1') then
		if idxcoureur < 0 then  
			ptscourse = matrice.course[idxcourse].MaxCourse;
		else
			if raceData.Clt > 0 then
				ptscourse = raceData.Pts;
			else
				if raceData.Tps == -500 or raceData.Tps == -800 or raceData.Tps == -600 then
					ptscourse = matrice.defaut_point;
				end
			end
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
				adv.Alert('dans SetPtsTotalCourse, course '..idxcourse..', ptscourse = '..tostring(ptscourse));
			end
		end
	elseif string.find(matrice.course[idxcourse].Prendre, '2') then	-- toto
		if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
			adv.Alert('\n------------ dans SetPtsTotalCourse - nb manches = '..matrice.course[idxcourse].Nombre_de_manche..' pour la course '..idxcourse);
		end
		for i = 1, matrice.course[idxcourse].Nombre_de_manche do
			local clt = tMatrice_Ranking:GetCellInt('Clt'..idxcourse..'_run'..i, idxcoureur);
			if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
				adv.Alert('clt run '..i..' = '..clt);
			end
			if clt > 0 then
				local pts = tMatrice_Ranking:GetCellDouble('Pts'..idxcourse..'_run'..i, idxcoureur, -1);
				ptscourse = ptscourse + pts;
			-- else
				-- if raceData.Tps == -500 or raceData.Tps == -800 or raceData.Tps == -600 then
					-- ptscourse = matrice.defaut_point;
				-- end
			end
		end
		if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
			adv.Alert('dans SetPtsTotalCourse, course '..idxcourse..', ptscourse = '..tostring(ptscourse));
		end

	elseif string.find(matrice.course[idxcourse].Prendre, '3') then
		local clt = -1;
		if idxcoureur < 0 then  
			ptscourse = matrice.course[idxcourse].MaxCourse;
		else
			ptscourse = ptscourse + raceData.Pts;
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
				adv.Alert(' / on ajoute les pts du général : '..raceData.Pts..', ptscourse = '..ptscourse);
			end
			if matrice.course[idxcourse].Nombre_de_manche > 1 then
				for i = 1, matrice.course[idxcourse].Nombre_de_manche do
					local clt = tMatrice_Ranking:GetCellInt('Clt'..idxcourse..'_run'..i, idxcoureur);
					if clt > 0 then
						local pts = tMatrice_Ranking:GetCellDouble('Pts'..idxcourse..'_run'..i, idxcoureur);
						ptscourse = ptscourse + pts;
						if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
							adv.Alert(' / on ajoute les pts des manches : '..pts..', ptscourse = '..ptscourse);
						end
					end
				end
			end
		end
	elseif string.find(matrice.course[idxcourse].Prendre, '4') then
		if idxcoureur < 0 then
			ptscourse = matrice.course[idxcourse].MaxCourse + matrice.course[idxcourse].MaxManche;
		else
			if raceData.Clt > 0 then
				ptscourse = raceData.Pts;
			end
			if raceData.Bestclt > 0 and matrice.course[idxcourse].Nombre_de_manche > 1 then
				ptscourse = ptscourse + raceData.Bestpts;
			end
		end
	elseif string.find(matrice.course[idxcourse].Prendre, '5') then
		if idxcoureur < 0 then
			ptscourse = math.max(matrice.course[idxcourse].MaxCourse, matrice.course[idxcourse].MaxManche);
		else
			if matrice.course[idxcourse].Nombre_de_manche == 1 then
				ptscourse = raceData.Pts;
			else
				if raceData.Bestpts > raceData.Pts then
					ptscourse = raceData.Bestpts;
				else
					ptscourse = raceData.Pts;
				end
			end
		end
	elseif string.find(matrice.course[idxcourse].Prendre, '6') then
		tMatrice_Ranking:SetCellNull('Selection'..idxcourse, idxcoureur);
		local tRuns = raceData.Runs;
		local tPts = {};
		for run = 1, matrice.course[idxcourse].Nombre_de_manche do
			local ptsRun = raceData.Runs[run].Pts;
			table.insert(tPts, {Run = run, PtsRun = ptsRun});
		end

		table.sort(tPts, function(a, b)
			return a.PtsRun > b.PtsRun  -- Tri décroissant
		end)
		local best1 = tPts[1].PtsRun;
		local bestRun1 = tPts[1].Run
		local best2 = tPts[2].PtsRun;
		local bestRun2 = tPts[2].Run;
		local selection = ',Pts'..idxcourse..'_run'..bestRun1..',Pts'..idxcourse..'_run'..bestRun2..',Pts'..idxcourse..'_total';
		tMatrice_Ranking:SetCell('Selection'..idxcourse, idxcoureur, selection);
		ptscourse = best1 + best2;
	elseif string.find(matrice.course[idxcourse].Prendre, '7') then
		-- tMatrice_Ranking:SetCellNull('Selection'..idxcourse, idxcoureur);
		-- local tRuns = raceData.Runs;
		-- local tPts = {};
		-- for run = 1, matrice.course[idxcourse].Nombre_de_manche do
			-- local ptsRun = raceData.Runs[run].Pts;
			-- table.insert(tPts, {Run = run, PtsRun = ptsRun});
		-- end
		-- if matrice.comboTypePoint == 'Points place' then
			-- table.sort(tPts, function(a, b)
				-- return a.PtsRun > b.PtsRun ;
			-- end)
		-- else
			-- table.sort(tPts, function(a, b)
				-- return a.PtsRun < b.PtsRun ;
			-- end)
		-- end
		if matrice.course[idxcourse].Nombre_de_manche == 1 then
			raceData.Bestrun = 1;
			raceData.Bestpts = raceData.Runs[1].Pts;
			ptscourse = raceData.Bestpts;
			selection = ',Pts'..idxcourse..'_run'..bestRun;
		end
		-- local bestRun = tPts[1].Run;
		-- local bestpts = tPts[1].PtsRun;
		-- local selection = ',Pts'..idxcourse..'_run'..bestRun;
		-- raceData.Pts = bestpts;
		-- raceData.PtsTotal = bestpts;
		-- raceData.Bestpts = -1;
		-- ptscourse = bestpts;
		bestRun = raceData.Bestrun;
		ptscourse = raceData.Bestpts;
		bestpts = ptscourse;
		-- local selection = ',Pts'..idxcourse..'_run'..bestRun;
		-- tMatrice_Ranking:SetCell('Selection'..idxcourse, idxcoureur, selection);
		if code_coureur == code_coureur_pour_debug then
			adv.Alert(' on est dans SetPtsTotalCourse pour la course '..idxcourse..', bestRun = '..bestRun..', bestpts = '..bestpts..', ptscourse = '..ptscourse);
		end
	end
	if matrice.course[idxcourse].Manche == 'Oui' then
		ptscourse = raceData.Runs[1].Pts
		if code_coureur == code_coureur_pour_debug then
			adv.Alert(' on est dans SetPtsTotalCourse - course '..idxcourse..' manche sèche, ptscourse = '..ptscourse);
		end
	end
	if raceData.Tps > 0 or raceData.Tps == -500 or raceData.Tps == -800 then
		if not string.find(matrice.course[idxcourse].Prendre, '2') then
			ptscourse = ptscourse + matrice.numPtsPresence;
		end
	end
	if code_coureur == code_coureur_pour_debug then
		adv.Alert('\n - dans SetPtsTotalCourse, on retourne pour la course '..idxcourse..', ptscourse = '..ptscourse);
	end

	return ptscourse;
end

function SortTable(sens, array, keys, code_coureur_en_cours)	-- tri des tables coursesData
	if code_coureur_en_cours and code_coureur_en_cours == code_coureur_pour_debug then
		adv.Alert('SortTable - sens = '..sens);
		for k,v in pairs(array) do
			adv.Alert('Key '..k..'='..tostring(v));
			if type(v) == 'table' then
				for i,j in pairs(v) do
					adv.Alert('Key '..i..'='..tostring(j));
					adv.Alert('type de '..i..' = '..type(j));
				end
			end
			adv.Alert('\n');
		end
	end
	if #keys == 1 then
		table.sort(array, function (u,v)
			if sens == '>' then
				return
					 u[keys[1]] > v[keys[1]];
			else
				return 
					 u[keys[1]] < v[keys[1]];
			end
		end)
	elseif #keys == 2 then
		table.sort(array, function (u,v)
			if sens == '>' then
				return
					 u[keys[1]] < v[keys[1]] or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] > v[keys[2]]);
			else
				return
					 u[keys[1]] < v[keys[1]] or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] < v[keys[2]]);
			end
		end)
	elseif #keys == 3 then
		table.sort(array, function (u,v)
			if sens == '>' then
				return
					 u[keys[1]] < v[keys[1]] or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] < v[keys[2]]) or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] == v[keys[2]] and u[keys[3]] > v[keys[3]]);
			else
				return
					 u[keys[1]] < v[keys[1]] or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] < v[keys[2]]) or
					(u[keys[1]] == v[keys[1]] and u[keys[2]] == v[keys[2]] and u[keys[3]] < v[keys[3]]);
			end
		end)
	elseif #keys == 4 then
		table.sort(array, function (u,v)
			if sens == '>' then
				return
					 u[keys[1]]<v[keys[1]] or
					(u[keys[1]]==v[keys[1]] and u[keys[2]]<v[keys[2]]) or
					(u[keys[1]]==v[keys[1]] and u[keys[2]]==v[keys[2]] and u[keys[3]]<v[keys[3]]) or 
					(u[keys[1]]==v[keys[1]] and u[keys[2]]==v[keys[2]] and u[keys[3]]==v[keys[3]] and u[keys[4]] > v[keys[4]]);
			else
				return
					 u[keys[1]]<v[keys[1]] or
					(u[keys[1]]==v[keys[1]] and u[keys[2]]<v[keys[2]]) or
					(u[keys[1]]==v[keys[1]] and u[keys[2]]==v[keys[2]] and u[keys[3]]<v[keys[3]]) or 
					(u[keys[1]]==v[keys[1]] and u[keys[2]]==v[keys[2]] and u[keys[3]]==v[keys[3]] and u[keys[4]] < v[keys[4]]);
			end
		end)
	end
end

function SetPtsMaxiBloc1();	-- calcul des points maximum possible pour les courses du bloc 1. Les critères de calculs sont appliqués.
	matrice.MaxiPtsBloc1 = 0;
	-- un critère "au maximum" est toujours vrai
	-- matrice.numTypeCritere :
	-- 0 = pas de critère de calcul
	-- 1 = critere sans bloc : les nombres sont dans les Combien x des Matrices. Toutes les courses sont de bloc 1. 
	-- 2 = critere avec bloc : Idem matrice.numTypeCritere1 avec gestion des blocs en plus
	-- 3 = critere avec bloc : Idem matrice.numTypeCritere2 avec gestion des blocs et possibilité d'aller chercher dans le même bloc x meilleures manches de la discipline indépendament des courses en plus.
	-- 4 = critere avec bloc : Idem 3 mais on va chercher les manches indépendemment des blocs.
	matrice.MaxiPtsBloc1 = 0;
	
	local prise = 0;
	local pts_premier = 0;
	local ptscourse = 0;
	local ptsmanche = 0;
	
	if matrice.numTypeCritere == 0 then					-- aucun tri est nécessaire toutes les courses sont du bloc 1
		for i = 0, tMatrice_Courses:GetNbRows() -1 do
			if tMatrice_Courses:GetCellInt('Bloc', i) == 2 then
				break;
			end
			local coefcourse = tMatrice_Courses:GetCellInt('Coef_course', i);
			local coefmanche = tMatrice_Courses:GetCellInt('Coef_manche', i);
			local prendre = tMatrice_Courses:GetCell('Prendre', i);
			if string.find(prendre, '1') then
				ptscourse = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefcourse / 100;
				pts_premier = pts_premier + ptscourse; 
			elseif string.find(prendre, '2') then
				for idxrun = 1, tMatrice_Courses:GetCellInt('Nombre_de_mancheCoef_course', i) do
					ptsmanche = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefmanche / 100;
					pts_premier = pts_premier + ptsmanche;
				end
			elseif string.find(prendre, '3') then
				ptscourse = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefcourse / 100;
				pts_premier = pts_premier + ptscourse; 
				for idxrun = 1, tMatrice_Courses:GetCellInt('Nombre_de_mancheCoef_course', i) do
					ptsmanche = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefmanche / 100;
					pts_premier = pts_premier + ptsmanche;
				end
			elseif string.find(prendre, '4') then
				ptscourse = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefcourse / 100;
				ptsmanche = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefmanche / 100;
				pts_premier = pts_premier + ptscourse + ptsmanche;
			elseif string.find(prendre, '5') then
				ptscourse = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefcourse / 100;
				ptsmanche = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefmanche / 100;
				pts_premier = pts_premier + math.max(ptscourse, ptsmanche);
			elseif string.find(prendre, '6') then
				ptscourse = 0;
				ptsmanche = GetPointPlace(1, matrice.course[(i+1)].Grille) * coefmanche / 100;
				pts_premier = pts_premier + math.max(ptscourse, ptsmanche);
			end
		end
		matrice.MaxiPtsBloc1 = pts_premier;
	elseif matrice.numTypeCritere == 1 then				-- on trie par discipline. On avait forcé les blocs à 1.
		-- matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
		for idxcritere = 1, #matrice.table_critere do
			local critere = matrice.table_critere[idxcritere];
			local nb_courses_prises = 0;
		-- matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
			for i = 0, tMatrice_Courses:GetNbRows()-1 do
				if tMatrice_Courses:GetCellInt('Bloc', i) > 1 then
					break;
				end
				local pts_premier = GetPointPlace(1, matrice.course[(i+1)].Grille)
				local discipline = tMatrice_Courses:GetCell('Code_discipline', i);
				local prendre = tMatrice_Courses:GetCell('Prendre', i);
				local coefcourse = tMatrice_Courses:GetCellInt('Coef_course', i);
				local coefmanche = tMatrice_Courses:GetCellInt('Coef_manche', i);
				local nombredemanche = tMatrice_Courses:GetCellInt('Nombre_de_manche', i);
				if string.find(discipline, matrice.table_critere[idxcritere].Discipline) then	-- la course est dans la discipline du critère
					if tMatrice_Courses:GetCellInt('Prise', i) == 0 then	-- course pas encore prise
						if nb_courses_prises < matrice.table_critere[idxcritere].NbCombien then
							tMatrice_Courses:SetCell('Prise', i, 1);
							nb_courses_prises = nb_courses_prises + 1;
							if prendre == 'Classement général' then
								matrice.MaxiPtsBloc1 = matrice.MaxiPtsBloc1 + (pts_premier * coefcourse / 100); 
							elseif string.find(prendre, 'à') then
								matrice.MaxiPtsBloc1 = matrice.MaxiPtsBloc1 + (pts_premier * coefmanche * nombredemanche / 100); 
							elseif string.find(prendre, 'Idem') then
								matrice.MaxiPtsBloc1 = matrice.MaxiPtsBloc1 + (pts_premier * coefmanche * nombredemanche / 100) + (pts_premier * coefcourse / 100); 
							elseif string.find(prendre, 'PLUS') then
								matrice.MaxiPtsBloc1 = matrice.MaxiPtsBloc1 + (pts_premier * coefmanche / 100) + (pts_premier * coefcourse / 100); 
							elseif string.find(prendre, 'OU') then
								matrice.MaxiPtsBloc1 = matrice.MaxiPtsBloc1 + (pts_premier * coefcourse / 100); 
							end
							if nb_courses_prises == matrice.table_critere[idxcritere].NbCombien then
								if string.find(matrice.table_critere[idxcritere].Prendre, 'maximum') or string.find(matrice.table_critere[idxcritere].Prendre, 'exactement') then
									break;
								end
							end
						end
					end
				end
			end
		end
	end
	if matrice.MaxiPtsBloc1 == math.floor(matrice.MaxiPtsBloc1) then 
		matrice.MaxiPtsBloc1 = math.floor(matrice.MaxiPtsBloc1); 
	end;
end

function ParseCriterex(critere, debugcombien)
	-- for k,v in pairs(critere) do
		-- adv.Alert('Key '..k..'='..tostring(v));
		-- if type(v) == 'table' then
			-- for i,j in pairs(v) do
				-- adv.Alert('Key '..i..'='..tostring(j));
			-- end
		-- end
		-- adv.Alert('\n');
	-- end
	local criterex = critere.Critere;
	local type_critere = critere.TypeCritere;
	local itemx = critere.Item;
	local blocx = critere.Bloc;
	local disciplinex = critere.Discipline;
	local prendrex = critere.Prendre;
	local combienx = critere.Combien;
	local nbcombienx = critere.NbCombien;
	local surx = critere.Sur;
	
	nbcombienx, surx = TransformeCombien(disciplinex, blocx, combienx, debugcombien);
	
	return criterex, itemx, blocx, disciplinex, prendrex, combienx, nbcombienx, surx;

end

function SetPtsTotalMatrice(idxcoureur, coursexData);	-- calcul des points totaux de la matrice
	local code_coureur_en_cours = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
	local identite = '';
	local selection = '';
	if code_coureur_en_cours == code_coureur_pour_debug or code_coureur_en_cours == code_debug then
		identite = tMatrice_Ranking:GetCell('Identite', idxcoureur)
		adv.Alert('\ndans SetPtsTotalMatrice, coureur '..idxcoureur..' : '..tMatrice_Ranking:GetCell('Identite', idxcoureur)..', numTypeCritere = '..matrice.numTypeCritere..', #matrice.table_critere = '..#matrice.table_critere);
		adv.Alert('la taille du tableau coursexData{} est : '..#coursexData);
	end
	-- un critère "au maximum" est toujours vrai
	-- matrice.numTypeCritere :
	-- 0 = pas de critère de calcul
	-- 1 = critere sans bloc : les nombres sont dans les Combien x des Matrices. Toutes les courses sont de bloc 1. 
	-- 2 = critere avec bloc : Idem matrice.numTypeCritere1 avec gestion des blocs en plus
	-- 3 = critere avec bloc : Idem matrice.numTypeCritere2 avec gestion des blocs et possibilité d'aller chercher dans le même bloc x meilleures manches de la discipline indépendament des courses en plus.
	-- 4 = critere avec bloc : Idem 3 mais on va chercher les manches indépendemment des blocs.
	local prise = 0;
	local ptsMatrice = 0;
	local ajouter = 0;
	local ptsBloc1 = 0;
	local tbolCritere = {};
		
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Meilleure manche de la course"
	if matrice.numTypeCritere == 0 then		-- aucun tri est nécessaire, on prend tout
		if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
			adv.Alert(' - on passe dans SetPtsTotalMatrice, pas de critère, taille de coursexData = '..#coursexData);
			for k,v in pairs(coursexData) do
				adv.Alert('Key '..k..'='..tostring(v));
				if type(v) == 'table' then
					for i,j in pairs(v) do
						adv.Alert('Key '..i..'='..tostring(j));
					end
				end
				adv.Alert('\n');
			end
		end
		local tcourses = {};
		for idxcourseData = 1, #coursexData do
			selection = '';
			local idxcourse = coursexData[idxcourseData].Ordre;
			local bestrun = coursexData[idxcourseData].BestRun;
			local bolCourse = Eval(coursexData[idxcourseData].Type, 'Course');
			if matrice.course[idxcourse].Discipline == 'CS' then
				matrice.course[idxcourse].Prendre = '1';
			end
			if string.find(matrice.course[idxcourse].Prendre, '1') then
				if bolCourse and coursexData[idxcourseData].Pts >= 0 then
					selection = 'Pts'..idxcourseData..'G,Pts'..idxcourseData..'_total';
				end
			elseif string.find(matrice.course[idxcourse].Prendre, '2') then
				if not bolCourse then
					if coursexData[idxcourseData].Clt > 0 then
						selection = tMatrice_Ranking:GetCell('Selection'..idxcourse, idxcoureur)..',Pts'..idxcourse..'_run'..coursexData[idxcourseData].Run;
					end
				end
			elseif string.find(matrice.course[idxcourse].Prendre, '3') then
				if coursexData[idxcourseData].Run == 0 then
					selection = selection..',Pts'..idxcourse..'G';
				else
					selection = selection..',Pts'..idxcourse..'_run'..coursexData[idxcourseData].Run;
				end
			elseif string.find(matrice.course[idxcourse].Prendre, '4') then
				if coursexData[idxcourseData].Pts >= 0 then
					selection = 'Pts'..idxcourseData..'G';
				end
				if coursexData[idxcourseData].BestRun > 0 then
					selection = selection..',Pts'..idxcourseData..'_run'..bestrun;
				end
				if selection:len() > 0 then
					selection = selection..',Pts'..idxcourseData..'_total';
				end
			elseif string.find(matrice.course[idxcourse].Prendre, '5') then
				if matrice.comboTypePoint == 'Points place' then
					if coursexData[idxcourseData].Pts >= coursexData[idxcourseData].BestPts then
						selection = selection..',Pts'..idxcourse..'G';
					else
						selection = selection..',Pts'..idxcourse..'_run'..bestrun;
					end
				else
					if coursexData[idxcourseData].Pts <= coursexData[idxcourseData].BestPts then
						selection = selection..',Pts'..idxcourse;
					else
						selection = selection..',Pts'..idxcourse..'_run'..bestrun;
					end
				end
				if selection:len() > 0 then
					selection = selection..',Pts'..idxcourseData..'_total';
				end
			elseif string.find(matrice.course[idxcourse].Prendre, '7') then

				-- ajouter = coursexData[idxcourseData].PtsTotal	;
			end
			if coursexData[idxcourseData].Clt == 100000 then
				selection = selection..',Z';
			end
			if selection:len() > 0 and not string.find(matrice.course[idxcourse].Prendre, '6')  then
				tMatrice_Ranking:SetCell('Selection'..idxcourse, idxcoureur, selection);
			end
			if not tcourses[idxcourse] then
				tcourses[idxcourse] = 'X';
				local pts_course = tMatrice_Ranking:GetCellDouble('Pts'..idxcourse..'_total', idxcoureur);
				ptsMatrice = ptsMatrice + pts_course;
				if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
					adv.Alert('\n dans SetPtsTotalMatrice, pts de la course '..idxcourse..' = '..pts_course..', ptsMatrice = '..ptsMatrice..' après la course '..idxcourse);
				end
				local bloc = coursexData[idxcourseData].Bloc;
				if bloc == 1 then 
					ptsBloc1 = ptsMatrice;
				end	
			end

		end
		return ptsBloc1, ptsMatrice;
	elseif matrice.numTypeCritere == 1 then				-- on trie par discipline. On avait forcé les blocs à 1.
		matrice.bloc2 = false;
		matrice.idem = false;
		for i = 1, #coursexData do
			coursexData[i].Bloc = 1;
			if string.find(coursexData[i].Type, 'Idem') then
				matrice.idem = true;
			end
		end
		if matrice.idem then
			for i = 1, #coursexData do
				coursexData[i].Type = 'Manche';
			end
		end
		SortTable(matrice.lastcompare, coursexData, {'Obligatoire', 'PtsTotal'});
		-- SortTable(matrice.lastcompare, coursexData, {'Bloc','Obligatoire','PtsTotal'});
		-- matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
		for idxcritere = 1, #matrice.table_critere do
			local debugcombien = false;
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
				debugcombien = true;
			end
			local criterex, itemx, blocx, disciplinex, prendrex, combienx, nbcombienx, surx = ParseCriterex(matrice.table_critere[idxcritere], debugcombien);
			local disciplines_critere = disciplinex:Split(',');
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
				adv.Alert('Dans SetPtsTotalMatrice, Critères de type '..matrice.numTypeCritere..' - Item = '..itemx..', Discipline = '..disciplinex..', Bloc = '..blocx..', en prendre '..nbcombienx..' sur '..surx);
			end
			local nb_courses_prises = 0;
			table.insert(tbolCritere, false);
			local prise = 0;
			local bolcritere = false;
			if string.find(prendrex, 'maximum') then
				bolcritere = true;
			end
			
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug or idxcoureur == -1 then
				adv.Alert('\naprès SortTable, on a : \n')
				for k,v in pairs(coursexData) do
					adv.Alert('Key '..k..'='..tostring(v));
					if type(v) == 'table' then
						for i,j in pairs(v) do
							adv.Alert('Key '..i..'='..tostring(j));
						end
					end
					adv.Alert('\n');
				end
			end
		-- matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
		-- à la manche,il y a autant de idxcourseData que de manche, Idem : on rajoute les données du général comme une manche 
			local selection = '';
			for idxcourseData = 1, #coursexData do
				selection = '';
				local idxcourse = coursexData[idxcourseData].Ordre;
				local disciplineok = false;
				-- local selection = tMatrice_Ranking:GetCell('Selection'..idxcourse, idxcoureur);
				local nombre_de_manche = matrice.course[idxcourse].Nombre_de_manche;
				local idxrun = coursexData[idxcourseData].Run;
				if matrice.table_critere[idxcritere].Discipline == '*' then
					coursexData[idxcourseData].Discipline = '*';
				end
				if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
					adv.Alert('----------------dans SetPtsTotalMatrice  matrice.numTypeCritere == 1,#coursexData = '..#coursexData);
					adv.Alert('Le coureur correspond : passage 1');
				end
				local tdiscipline = matrice.table_critere[idxcritere].Discipline:Split(',');
				local disciplineOK = false;
				for index = 1, #tdiscipline do
					if tdiscipline[index] == coursexData[idxcourseData].Discipline then
						disciplineOK = true;
					end
				end
		-- table.insert(matrice.course, 
			-- {Code = tMatrice_Courses:GetCell('Code', i), 
			-- Bloc = tMatrice_Courses:GetCellInt('Bloc', i), 
			-- Codex = tMatrice_Courses:GetCell('Codex', i), 
			-- Code_liste = tMatrice_Courses:GetCellInt('Code_liste', i), 
			-- Code_saison = tMatrice_Courses:GetCell('Code_saison', i), 
			-- Coef_course = tMatrice_Courses:GetCellInt('Coef_course', i), 
			-- Coef_manche = tMatrice_Courses:GetCellInt('Coef_manche', i), 
			-- Date_epreuve = tMatrice_Courses:GetCell('Date_epreuve', i), 
			-- Discipline = tMatrice_Courses:GetCell('Code_discipline', i),  
			-- Discipline_alpine = discipline_alpine, 
			-- Facteur_f = tMatrice_Courses:GetCellInt('Facteur_f', i), 
			-- Grille = placevaleur, 
			-- Nom = tMatrice_Courses:GetCell('Nom', i), 
			-- Nombre_de_manche = tMatrice_Courses:GetCellInt('Nombre_de_manche', i), 
			-- Obligatoire = tMatrice_Courses:GetCellInt('Obligatoire', i), 
			-- Ordre = idxcourse, 
			-- Prendre = tMatrice_Courses:GetCell('Prendre', i),
			-- Skip = tMatrice_Courses:GetCellInt('Skip', i),
			-- Manche = tMatrice_Courses:GetCell('Manche', i), 
			-- Station = tMatrice_Courses:GetCell('Station', i), 
			-- Best_time = tMatrice_Courses:GetCellInt('Best_time', i), 
			-- Diff_maxi = tMatrice_Courses:GetCellInt('Diff_maxi', i),
			-- Last_clt = tMatrice_Courses:GetCellInt('Last_clt', i), 
			-- Last_time = tMatrice_Courses:GetCellInt('Last_time', i), 
			-- Tps_maxi = tMatrice_Courses:GetCellInt('Tps_maxi', i), 
			-- Participation = 0,
			-- Runs = {}
			-- });
				if disciplineOK then	-- la course est dans la discipline du critère
					if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
						adv.Alert('--------------------------------------------');
						adv.Alert('la course '..idxcourseData..' en '..coursexData[idxcourseData].Discipline..' est dans la discipline du critère : '..matrice.table_critere[idxcritere].Discipline);
					end
					if coursexData[idxcourseData].Prise == 0 then	-- course pas encore prise
						if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
							adv.Alert('--------------------------------------------');
							adv.Alert('Type critère = 1, la course '..idxcourseData.." n'est pas encore prise");
						end
						if nb_courses_prises < nbcombienx then
							coursexData[idxcourseData].Prise = 1;
							nb_courses_prises = nb_courses_prises + 1;
							if coursexData[idxcourseData].Type == 'Course' then
								--if selection:len() == 0 then
									selection = selection..'Pts'.. idxcourse..'G,Pts'.. idxcourse..'_total,'; 
									if matrice.course[idxcourse].Nombre_de_manche == 1 then
										selection = selection..'Pts'..idxcourse..'_run1,';
									end
								--end
							else
								if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
									adv.Alert('--------------------------------------------');
									adv.Alert('coursexData['..idxcourseData..'].Run = '..coursexData[idxcourseData].Run);
								end
								selection = selection..'Pts'.. idxcourse..'_run'..coursexData[idxcourseData].Run..','
								if coursexData[idxcourseData].Run == 0 then
									selection = selection..'Pts'.. idxcourse..'G,';
								end
							end
							ptsMatrice = ptsMatrice + coursexData[idxcourseData].PtsTotal;
							if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
								adv.Alert('--------------------------------------------');
								adv.Alert('Type critère = 1, on prend coursexData['..idxcourseData.."] du tableau d'idxcourse avec discipline = "..coursexData[idxcourseData].Discipline..', nb_courses_prises = '..nb_courses_prises..' / '..tostring(combienx)..' avec '..coursexData[idxcourseData].PtsTotal..' Pts, on enregistre la selection = '..selection..'\nptsMatrice = '..ptsMatrice);
							end
							--if selection:len() == 0 then
								if coursexData[idxcourseData].BestClt == 100000 then
									selection = selection..',Z';
								end
							--end
							if string.find(matrice.course[coursexData[idxcourseData].Ordre].Prendre, '4') or string.find(matrice.course[coursexData[idxcourseData].Ordre].Prendre, '7')then
								if coursexData[idxcourseData].BestRun > 0 then
									selection = selection..',Pts'..coursexData[idxcourseData].Ordre..'_run'..coursexData[idxcourseData].BestRun ;
								end
							end
							if string.find(matrice.course[coursexData[idxcourseData].Ordre].Prendre, '5') then
								if coursexData[idxcourseData].BestRun > 0 then
									if string.find(matrice.comboTypePoint, 'place') then
										if coursexData[idxcourseData].BestPts > coursexData[idxcourseData].Pts then
											selection = 'Pts'..coursexData[idxcourseData].Ordre..'_run'..coursexData[idxcourseData].BestRun ;
										end
									else
										if coursexData[idxcourseData].BestPts < coursexData[idxcourseData].Pts then
											selection = 'Pts'..coursexData[idxcourseData].Ordre..'_run'..coursexData[idxcourseData].BestRun ;
										end
									end
								end
							end
							tMatrice_Ranking:SetCell('Selection'..idxcourse, idxcoureur, selection);
							if nb_courses_prises == nbcombienx then
								if string.find(matrice.table_critere[idxcritere].Prendre, 'maximum') or string.find(matrice.table_critere[idxcritere].Prendre, 'exactement') then
									if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
										adv.Alert('le critère '..idxcritere..' est rempli, on fait break !!');
									end
									break;
								end
							end
						end
					end				
				else
					if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
						adv.Alert('--------------------------------------------');
						adv.Alert('la course '..idxcourseData..' en '..coursexData[idxcourseData].Discipline.." n'est pas dans la discipline du critère : "..matrice.table_critere[idxcritere].Discipline);
					end
				end
			end
			if string.find(matrice.table_critere[idxcritere].Prendre, 'minimum') and nb_courses_prises < nbcombienx then
				bolcritere = false;
			end
			if string.find(matrice.table_critere[idxcritere].Prendre, 'exactement') then
				if nb_courses_prises ~= nbcombienx then
					bolcritere = false;
				end
			end
			if string.find(matrice.table_critere[idxcritere].Prendre, 'maximum') then
				bolcritere = bolcritere or true;
			end
			if bolcritere == false then
				tbolCritere[#tbolCritere] = false;
			end
		end
		for i = 1, #tbolCritere do
			if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
				adv.Alert('le critere n° '..i..' est '..tostring(tbolCritere[i]));
			end
			if tbolCritere[i] == false then
				-- return -1, -1;
			end
		end
		if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
			adv.Alert(code_coureur_pour_debug..', ptsMatrice = '..tostring(ptsMatrice)..', ptsBloc1 = '..ptsBloc1);
		end
		ptsBloc1 = ptsBloc1 + ajouter;
		ptsMatrice = ptsMatrice + ajouter;
		return ptsBloc1, ptsMatrice;	
	else	-- matrice.nnumTypeCritere > 1, on trie par bloc et discipline. 
		local selection = '';
		if code_coureur_en_cours == code_coureur_pour_debug then
			adv.Alert('\nnumTypeCritere - Dans SetPtsTotalMatrice lecture des criteres pour '..identite..' :')
			for k,v in pairs(matrice.table_critere) do
				adv.Alert('Key '..k..'='..tostring(v));
				if type(v) == 'table' then
					for i,j in pairs(v) do
						adv.Alert('Key '..i..'='..tostring(j));
					end
				end
				adv.Alert('\n');
			end
		end
		-- table.insert(matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur});
		for idxcritere = 1, #matrice.table_critere do
			criterex, itemx, blocx, disciplinex, prendrex, combienx, nbcombienx, surx = ParseCriterex(matrice.table_critere[idxcritere]);
			local disciplines_critere = disciplinex:Split(',');
			if code_coureur_en_cours == code_coureur_pour_debug then
				adv.Alert('\nDans SetPtsTotalMatrice, Critères de type '..matrice.numTypeCritere..' - Item = '..matrice.table_critere[idxcritere].Item..', Discipline = '..matrice.table_critere[idxcritere].Discipline..', Bloc = '..matrice.table_critere[idxcritere].Bloc..', en prendre '..matrice.table_critere[idxcritere].NbCombien..' '..matrice.table_critere[idxcritere].Prendre..' sur '..matrice.table_critere[idxcritere].Sur);
			end
			table.insert(tbolCritere, false);
			local prise = 0;
			local bolcritere = false;
			if string.find(prendrex, 'maximum') then
				bolcritere = true;
			end
			if matrice.table_critere[idxcritere].Item == 'Course' then
				item = 'Course';
				colpts = 'PtsTotal';
				if code_coureur_en_cours == code_coureur_pour_debug then
					for idxcourse = 1, #coursexData do
						adv.Alert('Item = Course - avant tri, course '..idxcourse..', '..colpts..' = '..coursexData[idxcourse].PtsTotal..', type de la course = '..coursexData[idxcourse].Type..', discipline = '..coursexData[idxcourse].Discipline);
						-- adv.Alert(prendrex..' - course lue n° '..idxcourse..' à prendre, Ordre = '..ordrecourse..', Clt = '..coursexData[idxcourse].Clt..', PtsTotal = '..coursexData[idxcourse].PtsTotal..', Discipline = '..coursexData[idxcourse].Discipline..', Bloc = '..coursexData[idxcourse].Bloc..', coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]..', classement : '..prendre..', avant la prise, prise = '..prise..', nbcombienx = '..nbcombienx);
					end
				end
				SortTable(matrice.lastcompare, coursexData, {'Bloc', 'Obligatoire', colpts},code_coureur_en_cours);
				if code_coureur_en_cours == code_coureur_pour_debug then
					for idxcourse = 1, #coursexData do
						adv.Alert('Item = Course, après tri, course '..coursexData[idxcourse].Ordre..', '..colpts..' = '..coursexData[idxcourse].PtsTotal..', type de la course = '..coursexData[idxcourse].Type..', discipline = '..coursexData[idxcourse].Discipline);
						-- adv.Alert(prendrex..' - course lue n° '..idxcourse..' à prendre, Ordre = '..ordrecourse..', Clt = '..coursexData[idxcourse].Clt..', PtsTotal = '..coursexData[idxcourse].PtsTotal..', Discipline = '..coursexData[idxcourse].Discipline..', Bloc = '..coursexData[idxcourse].Bloc..', coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]..', classement : '..prendre..', avant la prise, prise = '..prise..', nbcombienx = '..nbcombienx);
					end
				end
			else
				item = 'Manche';
				colpts = 'BestPts';
				if code_coureur_en_cours == code_coureur_pour_debug then
					for idxcourse = 1, #coursexData do
						adv.Alert('Item = Manche - avant tri, course '..idxcourse..', '..colpts..' = '..coursexData[idxcourse].PtsTotal..', type de la course = '..coursexData[idxcourse].Type..', discipline = '..coursexData[idxcourse].Discipline);
						-- adv.Alert(prendrex..' - course lue n° '..idxcourse..' à prendre, Ordre = '..ordrecourse..', Clt = '..coursexData[idxcourse].Clt..', PtsTotal = '..coursexData[idxcourse].PtsTotal..', Discipline = '..coursexData[idxcourse].Discipline..', Bloc = '..coursexData[idxcourse].Bloc..', coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]..', classement : '..prendre..', avant la prise, prise = '..prise..', nbcombienx = '..nbcombienx);
					end
				end
				SortTable(matrice.lastcompare, coursexData, {'Bloc', 'Obligatoire', colpts},code_coureur_en_cours);
				if code_coureur_en_cours == code_coureur_pour_debug then
					for idxcourse = 1, #coursexData do
						adv.Alert('Item = Manche, après tri des manches, course '..coursexData[idxcourse].Ordre..', '..colpts..' = '..coursexData[idxcourse].BestPts..', type de la course = '..coursexData[idxcourse].Type)
						-- adv.Alert(prendrex..' - course lue n° '..idxcourse..' à prendre, Ordre = '..ordrecourse..', Clt = '..coursexData[idxcourse].Clt..', PtsTotal = '..coursexData[idxcourse].PtsTotal..', Discipline = '..coursexData[idxcourse].Discipline..', Bloc = '..coursexData[idxcourse].Bloc..', coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]..', classement : '..prendre..', avant la prise, prise = '..prise..', nbcombienx = '..nbcombienx);
					end
				end
			end
			-- table.insert(coursexData, {Code = matrice.course[idxcourse].Code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
				-- Type = 'course', Bloc = matrice.course[idxcourse].Bloc, Discipline = matrice.course[idxcourse].Discipline, Tps = raceData.Tps, Prise = 0;
				-- Clt = raceData.Clt, Pts = raceData.Pts, MaxiPtsTotal = matrice.course[idxcourse].MaxiPts, BestRun = raceData.Bestrun, Run = 0,
				-- BestClt = raceData.Bestclt, BestPts = raceData.Bestpts, PtsTotal = raceData.PtsTotal, NbManches = matrice.course[idxcourse].Nombre_de_manche});
			for idxcourse = 1, #coursexData do
				if coursexData[idxcourse].Type == item then
					local disciplineok = false;
					local ordrecourse = coursexData[idxcourse].Ordre;
					if matrice.numTypeCritere == 4 then
						coursexData[idxcourse].Bloc = 1;
					end
					
					if coursexData[idxcourse].Bloc == matrice.table_critere[idxcritere].Bloc then	-- la course appartient au bloc du critère
						for index = 1, #disciplines_critere do
							if disciplines_critere[index] == '*' or coursexData[idxcourse].Discipline == disciplines_critere[index] then	-- la course est dans la discipline du critère
								disciplineok = true;
								break;
							end
						end
						-- if item == 'Manche' and coursexData[idxcourse].NbManches == 1 then
							-- if coursexData[idxcourse].Manche == 'Non' then
								-- disciplineok = false;
							-- end
						-- end
						if disciplineok == true then
							coursexData[idxcourse][item] = 0;
							local prendre =  matrice.course[ordrecourse].Prendre;
							if code_coureur_en_cours == code_coureur_pour_debug then
								adv.Alert('\n----- disciplineok == true '..prendrex..' - course lue n° '..idxcourse..' à prendre, Ordre = '..ordrecourse..', Clt = '..coursexData[idxcourse].Clt..', PtsTotal = '..coursexData[idxcourse].PtsTotal..', Discipline = '..coursexData[idxcourse].Discipline..' \n     , Bloc = '..coursexData[idxcourse].Bloc..', coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]..', Prendre : '..prendre..', avant la prise, Prise = '..prise..', nbcombienx = '..nbcombienx);
							end
							if coursexData[idxcourse].BestPts >= 0 then
								ajouter = 0;
							end
							-- if coursexData[idxcourse]Prise == 0 then 			
							-- 1.Classement général"
							-- 2.Classement à la manche"
							-- 3.Idem plus le classement général"
							-- 4.Général PLUS meilleure manche"
							-- 5.Général OU meilleure manche"
							-- 6.Deux meilleures manches sur x"
							-- 7.Deux meilleures manches sur x"
							-- if coursexData[idxcourse][item] == 0 and string.lower(coursexData[idxcourse].Type) == item then 	-- la course n'a pas encore été prise pour l'item en question
							if coursexData[idxcourse][item] == 0 then 	-- la course n'a pas encore été prise pour l'item en question
								if prise < nbcombienx then
									selection = tMatrice_Ranking:GetCell('Selection'..ordrecourse, idxcoureur);
									prise = prise + 1;
									coursexData[idxcourse][item] = 1;
									if code_coureur_en_cours == code_coureur_pour_debug then
										adv.Alert('course '..idxcourse..' prise, coursexData['..idxcourse..']['..item..'] = '..coursexData[idxcourse][item]);
									end
									if item == 'Course' then
										if string.find(prendre, '2') or string.find(prendre,'3') then
											if coursexData[idxcourse].Pts >= 0 then
												selection = 'Pts'..ordrecourse..'_run'..coursexData[idxcourse].Run..',';
												tMatrice_Ranking:SetCell('Selection'..ordrecourse, idxcoureur, selection);
												ptsMatrice = ptsMatrice + coursexData[idxcourse].Pts;
												if string.find(prendre, 'Idem') then
													selection = selection..',Pts'..ordrecourse..',';
												end
											end
										elseif string.find(prendre, '1') then
											if coursexData[idxcourse].Pts >= 0 then
												selection = 'Pts'..ordrecourse..'G,Pts'..ordrecourse..'_total';
												ptsMatrice = ptsMatrice + coursexData[idxcourse].Pts;
												if code_coureur_en_cours == code_coureur_pour_debug then
													adv.Alert('on prend les pts du général, coursexData[idxcourse].Pts = '..coursexData[idxcourse].Pts..', ptsMatrice '..ptsMatrice);
												end
											end
										elseif string.find(prendre, '4') then
											if coursexData[idxcourse].PtsTotal >= 0 then
												selection = 'Pts'..ordrecourse..'G,Pts'..ordrecourse..'_total';
												ptsMatrice = ptsMatrice + coursexData[idxcourse].PtsTotal;
												if coursexData[idxcourse].BestRun > 0 then
													selection = selection..',Pts'..ordrecourse..'_run'..coursexData[idxcourse].BestRun;
												end
											end
										elseif string.find(prendre, '5') then
											if coursexData[idxcourse].PtsTotal >= 0 then
												selection = 'Pts'..ordrecourse..'_total';
												ptsMatrice = ptsMatrice + coursexData[idxcourse].PtsTotal;
												if coursexData[idxcourse].Pts > coursexData[idxcourse].BestPts then
													selection = selection..',Pts'..ordrecourse..'G';
												else
													selection = selection..',Pts'..ordrecourse..'_run'..coursexData[idxcourse].BestRun;
												end
											end
										elseif string.find(prendre, '6') then
											local tPts = {};
											local best1Pts = nil;
											local best2Pts = nil;
											for idxrun = 1, coursexData[idxcourse].Nombre_de_manche do
												local pts_run = runData[idxrun].Pts
												table.insert(tPts, pts_run);
											end
											best1Pts, best2Pts = DeuxPlusGrands(tPts);
											coursexData[idxcourse].PtsTotal = best1Pts + best2Pts;
											if coursexData[idxcourse].PtsTotal >= 0 then
												selection = 'Pts'..ordrecourse..'_total';
												ptsMatrice = ptsMatrice + coursexData[idxcourse].PtsTotal;
												--selection = selection..',Pts'..ordrecourse..'G';
											end
										end
										if coursexData[idxcourse].BestClt == 100000 then
											selection = selection..',Z';
										end
										tMatrice_Ranking:SetCell('Selection'..ordrecourse, idxcoureur, selection);
										if code_coureur_en_cours == code_coureur_pour_debug then
											adv.Alert('On prend la course n° '..idxcourse..' d\'ordre '..ordrecourse..' : '..coursexData[idxcourse].Discipline..' avec '..coursexData[idxcourse].PtsTotal..' Pts');
											adv.Alert('critère de type > 1, on enregistre Selection'..coursexData[idxcourse].Ordre..' = '..selection);
										end
									end
									if item == 'Manche' then
										if matrice.numTypeCritere > 2 then
											selection = selection..',Pts'..ordrecourse..'_manche'..coursexData[idxcourse].BestRun;
											if code_coureur_en_cours == code_debug then
												adv.Alert('selection = '..selection);
											end
										end
										ptsMatrice = ptsMatrice + coursexData[idxcourse][colpts];
										selection = selection..',Pts'..ordrecourse..'_run'..coursexData[idxcourse].BestRun;
										tMatrice_Ranking:SetCell('Selection'..ordrecourse, idxcoureur, selection);
										if code_coureur_en_cours == code_coureur_pour_debug then
											adv.Alert('On prend dans la course n° '..idxcourse..' d\'ordre '..ordrecourse..' : '..coursexData[idxcourse].Discipline..' avec '..coursexData[idxcourse][colpts]..' Pts de la manche '..coursexData[idxcourse].BestRun..', \net selection = '..selection);
										end
									end
									if coursexData[idxcourse].Bloc == 1 then
										ptsBloc1 = ptsBloc1 + coursexData[idxcourse].PtsTotal;
									end
									if string.find(prendrex, 'minimum') and prise >= matrice.table_critere[i].NbCombien then
										bolcritere = true;
									end
									if string.find(prendrex, 'exactement') then
										if prise == nbcombienx then
											bolcritere = true;
										end
									end
								end

							end
						end
					end
				end
				if bolcritere == true then
					tbolCritere[#tbolCritere] = true;
				end
			end
		end
		for i = 1, #tbolCritere do
			if tbolCritere[i] == false then
				return matrice.defaut_point, matrice.defaut_point;
			end
		end
		ptsBloc1 = ptsBloc1 + ajouter;
		ptsMatrice = ptsMatrice + ajouter;
		if code_coureur_en_cours == code_coureur_pour_debug then
			adv.Alert('en fin de fonction SetPtsTotalMatrice, ptsBloc1 = '..ptsBloc1..', ptsMatrice = '..ptsMatrice);
		end
		return ptsBloc1, ptsMatrice;
	end
end

function CorrectionPtsPlace(idxcourse, coef, pts)	-- selon qu'un minimum de participation pour avoir la totalité des points est défini ou pas
	pts = pts or 0;
	if coef == 0 then
		return pts;
	end
	if coef > 0 then								-- Si oui, le coefficient de réduction est appliqué
		if matrice.course[idxcourse].participation < matrice.numMinimumArrivee then
			pts = pts * (matrice.coefReduction / 100);
		end
	end
	return pts;
end

function SetRangDepart()						-- fonction appelée en cas de création d'une nouvelle course à la fin des calculs
	for i = 0, tResultat:GetNbRows() -1 do		-- elle définit le rang de départ des coureurs en fonction des critères choisis
		local code_coureur = tResultat:GetCell('Code_coureur', i);
		if tCoureurs[code_coureur].Rang == 0 then
			tCoureurs[code_coureur].Rang = i + 1;
		end
		tResultat:SetCell('Rang', i, tCoureurs[code_coureur].Rang);
		if tResultat:GetCellInt('Dossard', i, -1) < 0 and tCoureurs[code_coureur].Rang > 0 then
			tResultat:SetCell('Dossard', i, tCoureurs[code_coureur].Rang);
			tResultat:SetCellNull('Rang', i);
		end
		base:TableUpdate(tResultat, i);
	end
	if matrice.debug == true then
		adv.Alert("SetRangDepart - tResultat:Snapshot('Resultat.db3')");
		tResultat:Snapshot('Resultat.db3');
	end
end

function OnCreateCourse()	--	Création d'une nouvelle course à la fin des calculs
	rEvenement = tEvenement:GetRecord();
	rEvenement:SetNull(); 
	rEvenement:Set('Nom', "Résultat - "..matrice.Titre);
	rEvenement:Set('Code_activite', matrice.comboActivite);
	rEvenement:Set('Code_entite', matrice.comboEntite);
	rEvenement:Set('Code_saison', matrice.Saison);
	rEvenement:Set('Code_gestion', 0);
	base:TableInsert(tEvenement, -1, 'Code_activite, Nom, Code_entite, Code_saison, Code_gestion');  -- -1 pour sauvegarder le record
	local code = base:GetLastAutoIncrement();
	matrice.code_inscription = code;
	rEvenement:Set('Code', code);
	tEpreuve = base:GetTable('Epreuve');
	local row = tEpreuve:AddRow();
	tEpreuve:SetCell('Code_evenement', row, matrice.code_inscription);
	tEpreuve:SetCell('Code_epreuve', row, 1);
	tEpreuve:SetCell('Code_activite', row, matrice.comboActivite);
	tEpreuve:SetCell('Code_entite', row, matrice.comboEntite);
	tEpreuve:SetCell('Code_saison', row, matrice.Saison);
	tEpreuve:SetCell('Code_origine', row, 'FFS');
	tEpreuve:SetCell('Code_calendrier', row, '');
	tEpreuve:SetCell('Code_gestion', row, 0);
	tEpreuve:SetCell('Code_regroupement', row, '?');
	tEpreuve:SetCell('Code_discipline', row, '?');
	tEpreuve:SetCell('Code_grille_categorie', row, '?');
	tEpreuve:SetCell('Code_categorie', row, '?');
	tEpreuve:SetCell('Sexe', row, matrice.comboSexe);
	tEpreuve:SetCell('Date_epreuve', row, '0000-00-00');
	base:TableInsert(tEpreuve, row);
	tCoureurs = {};
	local code_coureur = nil;
	for idxcoureur = 0, tMatrice_Ranking:GetNbRows() -1 do
		code_coureur = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
		tCoureurs[code_coureur] = {};
		tCoureurs[code_coureur].Rang = 0;
		tCoureurs[code_coureur].Ranked = true;
		tCoureurs[code_coureur].Pts = tMatrice_Ranking:GetCellDouble('Pts', idxcoureur);
		tCoureurs[code_coureur].Point = tMatrice_Ranking:GetCellDouble('Point', idxcoureur);
		if matrice.bibo and matrice.bibo > 0 then
			if string.find(matrice.typeTirage, '5.') then
				if tCoureurs[code_coureur].Point == 0 then
					tCoureurs[code_coureur].Ranked = false;
				end
			else
				if string.find(matrice.comboTypePoint, 'place') then
					if tCoureurs[code_coureur].Pts == 0 then
						tCoureurs[code_coureur].Ranked = false;
					end
				elseif tCoureurs[code_coureur].Pts > matrice.defaut_point then
					tCoureurs[code_coureur].Ranked = false;
				end
			end

		end
		local row = tResultat:AddRow();
		tResultat:SetCell('Code_evenement', row, matrice.code_inscription);
		tResultat:SetCell('Code_coureur', row, code_coureur);
		if matrice.inscriptionPresent ~= nil and matrice.garderDossards == true then
			tResultat:SetCell('Dossard', row, tMatrice_Ranking:GetCell('Dossard', idxcoureur))
		else
			tResultat:SetCellNull('Dossard');
		end
		tResultat:SetCell('Clt', row, tMatrice_Ranking:GetCellInt('Clt', idxcoureur));
		tResultat:SetCell('Point', row, tMatrice_Ranking:GetCellDouble('Point', idxcoureur));
		tResultat:SetCell('Nom', row, tMatrice_Ranking:GetCell('Nom', idxcoureur));
		tResultat:SetCell('Prenom', row, tMatrice_Ranking:GetCell('Prenom', idxcoureur));
		tResultat:SetCell('Sexe', row, tMatrice_Ranking:GetCell('Sexe', idxcoureur));
		tResultat:SetCell('Nation', row, tMatrice_Ranking:GetCell('Nation', idxcoureur));
		tResultat:SetCell('Comite', row, tMatrice_Ranking:GetCell('Comite', idxcoureur));
		tResultat:SetCell('Club', row, tMatrice_Ranking:GetCell('Club', idxcoureur));
		tResultat:SetCell('An', row, tMatrice_Ranking:GetCellInt('An', idxcoureur));
		tResultat:SetCell('Categ', row, tMatrice_Ranking:GetCell('Categ', idxcoureur));
		tResultat:SetCell('Groupe', row, tMatrice_Ranking:GetCell('Groupe', idxcoureur));
		tResultat:SetCell('Equipe', row, tMatrice_Ranking:GetCell('Equipe', idxcoureur));
		tResultat:SetCell('Critere', row, tMatrice_Ranking:GetCell('Critere', idxcoureur));
		base:TableInsert(Resultat, row);
	end
	base:TableLoad(Resultat, 'Code_evenement = '..matrice.code_inscription);
	-- on génère les rangs de départ
	-- 1.Global à la mêlée
	-- 2.Selon le classement du Challenge
	-- 3.Selon le classement du Challenge ET inversion des x meilleurs
	-- 4.Selon le classement du Challenge ET tirage au sort des x meilleurs
	-- 5.Selon les points inscription ET tirage au sort des x meilleurs
	-- 6.Conserver l'ordre des dossards (de la dernière course)
	-- 7.Inverser l'ordre des dossards (de la dernière course)
	local colbibo = nil;
	if string.find(matrice.typeTirage, '1.') then
		tResultat:OrderRandom('Clt');
		SetRangDepart();
		return;
	elseif string.find(matrice.typeTirage, '2.') then
		tResultat:OrderBy('Clt');
		SetRangDepart();
		return;
	elseif string.find(matrice.typeTirage, '3.') then
		tResultat:OrderBy('Clt');
		colbibo = 'Clt';
	elseif string.find(matrice.typeTirage, '4.') then
		tResultat:OrderBy('Clt');
		colbibo = 'Clt';
	elseif string.find(matrice.typeTirage, '5.') then
		tResultat:OrderBy('Point');
		colbibo = 'Point';
	elseif string.find(matrice.typeTirage, '6.') then
		return;
	elseif string.find(matrice.typeTirage, '7.') then
		tResultat:OrderBy('Dossard DESC');
		SetRangDepart();
		return;
	end
	local lastbibovalue = tonumber(tResultat:GetCell(colbibo, 14)) or 0;
	local value = 0;
	for idxcoureur = tResultat:GetNbRows()-1 , 0, -1 do
		code_coureur = tResultat:GetCell('Code_coureur', idxcoureur);
		if colbibo == 'Clt' then
			value = tResultat:GetCellInt(colbibo, idxcoureur);
		else
			value = tResultat:GetCellDouble(colbibo, idxcoureur);
		end
		if  value > lastbibovalue then
			tCoureurs[code_coureur].Bibo = false;
		else
			tCoureurs[code_coureur].Bibo = true;
		end
	end

	-- cas d'un tirage particulier pour les x meilleurs et les non classés;
	TableBibo = tResultat:Copy();
	TableBibo:SetName('TableBibo');
	TableNotRanked = tResultat:Copy();
	TableNotRanked:SetName('TableNotRanked')
	if matrice.bibo and matrice.bibo > 0 then
		for idxcoureur = TableNotRanked:GetNbRows() -1, 0, -1 do
			code_coureur = TableNotRanked:GetCell('Code_coureur', idxcoureur);
			if tCoureurs[code_coureur].Ranked == true then
				TableNotRanked:RemoveRowAt(idxcoureur);
			end
		end
		TableNotRanked:OrderRandom(colbibo);
		local rangNotRanked = tResultat:GetNbRows() - TableNotRanked:GetNbRows();
		for idxcoureur = 0, TableNotRanked:GetNbRows() -1 do
			code_coureur = TableNotRanked:GetCell('Code_coureur', idxcoureur);
			rangNotRanked = rangNotRanked + 1;
			tCoureurs[code_coureur].Rang = rangNotRanked;
			TableNotRanked:SetCell('Rang', idxcoureur, tCoureurs[code_coureur].Rang);
		end
		if matrice.debug == true then
			adv.Alert("OnCreateCourse - TableNotRanked:Snapshot('TableNotRanked.db3')");
			TableNotRanked:Snapshot('TableNotRanked.db3');
		end
		for idxcoureur = TableBibo:GetNbRows() -1, 0, -1 do
			code_coureur = TableBibo:GetCell('Code_coureur', idxcoureur);
			if tCoureurs[code_coureur].Bibo == false then
				TableBibo:RemoveRowAt(idxcoureur);
			end
		end
	-- 3.Selon le classement du Challenge ET inversion des x meilleurs
	-- 4.Selon le classement du Challenge ET tirage au sort des x meilleurs
	-- 5.Selon les points inscription ET tirage au sort des x meilleurs
		if string.find(matrice.typeTirage, '3.') then
			TableBibo:OrderBy('Clt DESC');
		else
			TableBibo:OrderRandom(colbibo);
		end
		for idxcoureur = 0, TableBibo:GetNbRows() -1 do
			code_coureur = TableBibo:GetCell('Code_coureur', idxcoureur);
			tCoureurs[code_coureur].Rang = idxcoureur +1;
			TableBibo:SetCell('Rang', idxcoureur, tCoureurs[code_coureur].Rang);
		end
		if matrice.debug == true then
			adv.Alert("OnCreateCourse - TableBibo:Snapshot('TableBibo.db3')");
			TableBibo:Snapshot('TableBibo.db3');
		end
		local rang = TableBibo:GetNbRows();
		for idxcoureur = 0, tResultat:GetNbRows() -1 do
			code_coureur = tResultat:GetCell('Code_coureur', idxcoureur);
			if tCoureurs[code_coureur].Rang == 0 then
				rang = rang+1;
				tCoureurs[code_coureur].Rang = rang;
			end
		end
	end
	SetRangDepart();
	TableBibo:Delete();
	TableNotRanked:Delete();
	base:TableLoad(tEvenement, 'Select * From Evenement Where Code = '..matrice.code_evenement)
end

function InitCombiSaut(idxcourse)
	if matrice.debug == true then
		adv.Alert('traitement de la course '..idxcourse..' en Combi-Saut');
	end
	-- tMatrice_Ranking:Snapshot('tMatrice_Ranking_avan_init_course'..idxcourse..'.db3')
	tCS = tCS or {};
	tCS[idxcourse] = {};
	tCS[idxcourse].facteur_f_discipline_alpine = tMatrice_Courses:GetCellInt('Facteur_f', idxcourse-1, 1010);
	matrice.course[idxcourse].Diff_maxi = 0;
	-- Recalculer tous les points course et les classements pour la course idxcourse. Manche 1 = saut, manche 2 = alpin
	-- longueur du meilleur en manche 1 = matrice.course[idxcourse][1].lasttime
	-- temps du meilleur en manche alpine = matrice.course[idxcourse][2].besttime
	-- on placera le total des points course dans Tpsidxcourse
	local colclt = 'Clt'..idxcourse;
	local coltps = 'Tps'..idxcourse;
	local coltps_saut = 'Tps'..idxcourse..'_run1';
	local collng_saut = 'Lng'..idxcourse..'_saut';
	local colpts_saut = 'Pts'..idxcourse..'_run1';
	local colclt_saut = 'Clt'..idxcourse..'_run1';
	local coltps_alpin = 'Tps'..idxcourse..'_run2';
	local colpts_alpin = 'Pts'..idxcourse..'_run2';
	local colclt_alpin = 'Clt'..idxcourse..'_run2';
	local saut_best = 0;
	tMatrice_Ranking:OrderBy(coltps_saut..' DESC');
	for row = 0, tMatrice_Ranking:GetNbRows() -1 do
		local lng = tMatrice_Ranking:GetCellInt(coltps_saut, row);
		if lng > 0 then
			saut_best = lng / 1000;
			break;
		end
	end
	tCS[idxcourse].tps_best = -1;
	tMatrice_Ranking:OrderBy(coltps_alpin);
	for row = 0, tMatrice_Ranking:GetNbRows() -1 do
		local tps = tMatrice_Ranking:GetCellInt(coltps_alpin, row);
		if tps > 0 then
			tCS[idxcourse].tps_best = tps;
			break;
		end
	end
	tCS[idxcourse].facteur_f = tonumber(GetValueCombiSaut('facteur_f')) or 350;
	tCS[idxcourse].valeur_c = tonumber(GetValueCombiSaut('valeur_c')) or 60;
	tCS[idxcourse].point_k =  tonumber(GetValueCombiSaut('point_k')) or 25;
	tCS[idxcourse].points_metre = tonumber(GetValueCombiSaut('points_metre')) or 2.5;
	matrice.penalisationsaut = 'Pénalisation de '..matrice.numPenalisationSaut..' points course à la manche de saut';
	-- point_k=25		un saut jusqu'au point k donne les pts de valeur_c
	-- points_metre=2.5	on ajoute ou on retire la valeur de points_metre par mètre en plus ou en moins du saut par rapport au point_k
	-- formule des points saut : valeur_c + ((lng du saut - point_k) * points_metre)
	-- pour un saut de 30m --> 60 + ((30-25) * 2.5) = 60 + 12.5 = 72.5 pts sauts
	-- pour un saut de 15m --> 60 + ((15-25) * 2.5) = 60 - 25 = 35 pts sauts
	-- pour un saut de 1m --> 60 + ((1-25) * 2.5) = 60 - 60 = 0 pts sauts
	tCS[idxcourse].pts_saut_best = tCS[idxcourse].valeur_c + ((saut_best - tCS[idxcourse].point_k) * tCS[idxcourse].points_metre);
	for idxcoureur = 0, tMatrice_Ranking:GetNbRows() -1 do
		local lng_saut = tMatrice_Ranking:GetCellInt(coltps_saut, idxcoureur) / 1000;
		local tps_alpin = tMatrice_Ranking:GetCellInt(coltps_alpin, idxcoureur);
		local tps_saut = -1;
		local pts_course_saut = -1;
		local pts_alpin = -1;
		tMatrice_Ranking:SetCell(coltps, idxcoureur, -1); 
		if code_coureur_pour_debug == tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) then
			adv.Alert('Pour '..tMatrice_Ranking:GetCell('Nom', idxcoureur)..', tps_alpin = '..tps_alpin..', lng_saut = '..lng_saut) ;
		end
		if lng_saut > 0 then
			tMatrice_Ranking:SetCell(collng_saut, idxcoureur, lng_saut..'m');
			tMatrice_Ranking:SetCell(coltps_saut, idxcoureur, 100000 - (lng_saut * 1000));
			pts_saut = tCS[idxcourse].valeur_c + ((lng_saut - tCS[idxcourse].point_k) * tCS[idxcourse].points_metre); -- points saut
			-- on calcule les points course 
			pts_course_saut = ((tCS[idxcourse].pts_saut_best - pts_saut) * tCS[idxcourse].facteur_f) / tCS[idxcourse].pts_saut_best; -- points course
			pts_course_saut = pts_course_saut + matrice.numPenalisationSaut;
			pts_course_saut = Round(pts_course_saut, 2);
			tMatrice_Ranking:SetCell(colpts_saut, idxcoureur, pts_course_saut);
			if code_coureur_pour_debug == tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) then
				adv.Alert('pts_course_saut = '..pts_course_saut) ;
			end
		else
			pts_saut = -1; pts_course_saut = -1;
			tMatrice_Ranking:SetCellNull(collng_saut, idxcoureur);
			tMatrice_Ranking:SetCell(coltps_saut, idxcoureur, -1);
		end
		pts_course_saut = Round(pts_course_saut, 2);
		tMatrice_Ranking:SetCell(colpts_saut, idxcoureur, pts_course_saut);
		if tps_alpin == 0 then tps_alpin = 1; end
		if tps_alpin > 0 then
			pts_alpin = GetPtsCourse(idxcourse, tps_alpin, tCS[idxcourse].tps_best, tCS[idxcourse].facteur_f_discipline_alpine)
			pts_alpin = Round(pts_alpin, 2);
			if code_coureur_pour_debug == tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) then
				adv.Alert('tps_alpin = '..tps_alpin..', tCS[idxcourse].tps_best = '..tCS[idxcourse].tps_best..', tCS[idxcourse].facteur_f_discipline_alpine = '..tCS[idxcourse].facteur_f_discipline_alpine..', pts_alpin = '..pts_alpin) ;
			end
		else
			pts_alpin = -1;
		end
		tMatrice_Ranking:SetCell(colpts_alpin, idxcoureur, pts_alpin);
		-- Ex pts_alpin = 25.55, pts_saut = 34.55 -> total 59.10, on multiplie par 100 avant de mettre le total dans la colonne de temps 
		if pts_alpin >= 0 and pts_course_saut >= 0 then
			total = (pts_alpin + pts_course_saut) * 100;
			total = Round(total, 0)
			if code_coureur_pour_debug == tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) then
				adv.Alert('total = '..total) ;
			end
		else
			total = -1;
		end
		if total == 0 then
			total = 1;
		end
		tMatrice_Ranking:SetCell(coltps, idxcoureur, total);
	end
	tMatrice_Ranking:SetRanking(colclt_alpin, coltps_alpin, '');
	tMatrice_Ranking:SetRanking(colclt_saut, coltps_saut, '');
	tMatrice_Ranking:SetRanking(colclt, coltps, '');
	if matrice.debug == true then
		adv.Alert("tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_init_combi_saut.db3')");
		tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_init_combi_saut.db3');
	end
end

function Calculer(panel_name, indice_filtrage)		-- fonction de calcul du résultat du Challenge/Combiné/Matrice
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		app.GetAuiFrame():MessageBox(
			"Vous devez ajouter des courses pour aller plus loin !!", 
			"Attention",
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING);
		return false;
	end
	local ok = ControleData();
	if ok == false then
		app.GetAuiFrame():MessageBox(
			"Vous devez enregistrer les paramètres pour aller plus loin !!", 
			"Attention",
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING);
		return false;
	end
	if matrice.scriptLUA and matrice.scriptLUA:len() > 0 then				-- lancement d'un script spécifique de marquage des coureurs par exemple
		dofile(matrice.scriptLUA);		-- le filtrage à venir en tiendra donc compte.
	end
	GetCritere();
	
	CreateMatriceRanking(indice_filtrage);
	-- tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_CreateMatriceRanking.db3');
	local filterCmd = '';
	if panel_name == 'printanalyse' then
		if not matrice.analyseGaucheDiscipline or not matrice.analyseGaucheListe then
			dlgConfig:MessageBox(
			"Vérifiez la liste support et la discipline dans les\nparamètres de l\'analyse !!!", 
			"Attention !!!",
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			);
			return false;
		end
	end
	if panel_name == 'printanalyse' or matrice.texteFiltreSupplementaire == 'Oui' then
		if tMatrice_Ranking:GetNbRows() > 0 then
			BuildClassementListe(matrice.analyseGaucheListe, 3);
			if dlgConfig:MessageBox(
				"Voulez vous appliquer un filtre supplémentaire pour cette analyse ?\n\nIl se rajoutera au filtre précédemment défini pour la sélection \nglobale des coureurs de la matrice.\n\nN.B. Ce filtre n'est pas stocké pour une utilisation ultérieure.", 
				"Attention !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
				) == msgBoxStyle.YES then
				filterCmd = wnd.FilterConcurrentDialog({ 
					sqlTable = tMatrice_Ranking,
					key = 'cmd'});
				if type(filterCmd) == 'string' and filterCmd:len() > 0 then
					tMatrice_Ranking:Filter(filterCmd, true);
					filterCmd = '';
					if tMatrice_Ranking:GetNbRows() == 0 then
						dlgConfig:MessageBox(
						"Aucun enregistrement correspond à ce filtrage !!!", 
						"Attention !!!",
						msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
						);
						return;
					end
				end
				if dlgConfig:MessageBox(
					"Voulez vous reclasser les coureurs après application du filtre ?\nEn répondant oui, les points seront recalculés.", 
					"Attention !!!",
					msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
					) == msgBoxStyle.YES then
					SetRankingBody()
				end
			end
		end				
	end
	-- idx = -1 pour l'analyse des performances 
	-- idx = 0 pour le filtre par points, on éliminera les points < ou > aux paramètres
	-- idx = 1 pour l'impression des points de la liste 1 et idx = 2 pour l'impression des points de la liste 2	
	-- les points seront lus dans la fonction GetPtsListe() par recherche du Code_coureur dans la table
	if matrice.comboListe1 and tonumber(matrice.comboListe1) > 0 then
		BuildClassementListe(matrice.comboListe1, 1);
	end
	if matrice.comboListe2 and tonumber(matrice.comboListe2) > 0 then
		BuildClassementListe(matrice.comboListe2, 2);
	end
		-- élimination des coureurs hors de la plage numPtsMini / numPtsMaxi si cette plage existe avec récupération des points FIS ou FFS 
	if matrice.comboRecalculFiltrePoints == 'Oui' then
		if matrice.comboListe0:len() > 1  then
			if matrice.numPtsBas > 0 or matrice.numPtsHaut > 0 and matrice.comboListe0 > 0 then
				BuildClassementListe(matrice.comboListe0, 0);
				local delete = false; 
				for idxcoureur = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
					local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
					local nom = tMatrice_Ranking:GetCell('Identite', idxcoureur);
					GetPtsListe(code_coureur, 0, idxcoureur);
					local pts = tMatrice_Ranking:GetCellDouble('Pts_last_discipline', idxcoureur, -1);
					delete = false;
					if matrice.numPtsBas > 0 and pts < matrice.numPtsBas then
						delete = true;
					end
					if matrice.numPtsHaut > 0 and pts > matrice.numPtsHaut then
						delete = true;
					end
					if delete == true then
						tMatrice_Ranking:RemoveRowAt(idxcoureur);
					end
				end
			end
		end
	end
	-- parcours de la table pour eliminer les < numDepartMini si applicable
	tMatrice_Courses:OrderBy('Date_epreuve, Codex');
	
	for idxcoureur = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
		local effacer = false;
		local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
		local nbdepart = 0;
		local tEtape = {};
		for idxcourse = 1, tMatrice_Courses:GetNbRows() do
			tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, -1);
			tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, -1);
			tMatrice_Ranking:SetCell('Pts_bloc1', idxcoureur, -1);
			local tps = tMatrice_Ranking:GetCellInt('Tps'..idxcourse, idxcoureur, -1);
			local etape = tMatrice_Courses:GetCellInt('Etape', idxcourse -1);
			if tps > 0 or tps == -500 or tps == -800 then
				nbdepart = nbdepart + 1;
				if etape > 0 then
					tEtape['Etape_'..etape] = {}
				end
			end
			
			tMatrice_Ranking:SetCell('Nb_depart', idxcoureur, nbdepart);
		end
		local nbetape = 0;
		for i = 1, 10 do
			if type(tEtape['Etape_'..i]) == 'table' then
				nbetape = nbetape + 1;
			end
		end
		tMatrice_Ranking:SetCell('Nb_etape', idxcoureur, nbetape);
		if matrice.numEtapeMini > 0 then
			if tMatrice_Ranking:GetCellInt('Nb_etape', idxcoureur) < matrice.numEtapeMini then
				effacer = true;
			end
		end
		if matrice.numDepartMini > 0 then
			if nbdepart < matrice.numDepartMini then
				effacer = true;
			end
		end
		if nbdepart == 0 then
			effacer = true;
		end
		if effacer == true then
			tMatrice_Ranking:RemoveRowAt(idxcoureur);
		end
	end
	
	SetRankingBody();
	-- tMatrice_Courses:Snapshot('tMatrice_Courses_apresSetRankingBody.db3');

	-- fixation des classements des courses ET des manches + récupération du meilleur temps des courses ET des manches. Idem pour le dernier
	-- pour le calcul des points course ou s'il faut imprimer les écarts de temps dans les colonnes xxx_diff les écarts de temps sont systématiquement calculés
	local idxcourse = 0;
	local idxrun = 0;

	-- cas particulier du combi-saut, on recalcule tous les points course pour la manche alpine et la manche de saut
	-- on reclasse les manches, on additionne les points des 2 manches, = Tps de la course et on reclasse la course
		
	tMatrice_Courses:OrderBy('Ordre');
	for i = 0, tMatrice_Courses:GetNbRows() -1 do
		local idxcourse = i + 1;
		local bloc = tMatrice_Courses:GetCellInt('Bloc', i);
		local best_time = tMatrice_Courses:GetCellInt('Best_time', i);
		local diff_maxi = tMatrice_Courses:GetCellInt('Diff_maxi', i);
		local tps_maxi = tMatrice_Courses:GetCellInt('Tps_maxi', i);
		local last_time = tMatrice_Courses:GetCellInt('Last_time', i);
		local last_clt = tMatrice_Courses:GetCellInt('Last_clt', i);
		local nb_abd_dsq = 0;
		local participation = 0;
		local bloc1maxi = 0;
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Deux meilleures manches sur x"
		if string.find(matrice.comboTypePoint, 'place') then
			if tMatrice_Courses:GetCellInt('Bloc', i) == 1 then
				if not string.find(matrice.comboPrendreBloc1, '2') then
					bloc1maxi = GetPointPlace(1, matrice.course[idxcourse].Grille) * matrice.coefDefautCourseBloc1 / 100;
					if string.find(matrice.comboPrendreBloc1, '3') then
						for run = 1, tMatrice_Courses:GetCellInt('Nombre_de_manche', i) do
							bloc1maxi = bloc1maxi + (GetPointPlace(1, matrice.course[idxcourse].Grille) * matrice.coefDefautMancheBloc1 / 100);
						end
					end
				elseif matrice.prendre_manche == true then
					for run = 1, tMatrice_Courses:GetCellInt('Nombre_de_manche', i) do
						bloc1maxi = bloc1maxi + (GetPointPlace(1, matrice.course[idxcourse].Grille) * matrice.coefDefautMancheBloc1 / 100);
					end
				end
			end
			tMatrice_Courses:SetCell('Bloc1_maxi', i, bloc1maxi);
		end
		if tMatrice_Courses:GetCell('Code_discipline', i) == 'CS' then
			InitCombiSaut(idxcourse);
		else
			participation = last_clt + nb_abd_dsq;
			matrice.course[idxcourse].Best_time = best_time;
			matrice.course[idxcourse].Diff_maxi = diff_maxi;
			matrice.course[idxcourse].Tps_maxi = tps_maxi;
			matrice.course[idxcourse].Last_clt = last_clt;
			matrice.course[idxcourse].Last_time = last_time;
			matrice.course[idxcourse].participation = participation
			
			tMatrice_Courses:SetCell('Participation', i, participation);
			tMatrice_Courses:SetCell('Best_time', i, best_time);
			tMatrice_Courses:SetCell('Diff_maxi', i, diff_maxi);
			tMatrice_Courses:SetCell('Tps_maxi', i, tps_maxi);
			tMatrice_Courses:SetCell('Last_time', i, last_time);
			tMatrice_Courses:SetCell('Last_clt', i, last_clt);

		end
	end
	if matrice.debug == true then
		adv.Alert("tMatrice_Courses:Snapshot('Matrice_Courses_avecdiff.db3')");
		tMatrice_Courses:Snapshot('Matrice_Courses_avecdiff.db3')
	end


	-- parcours de la table pour fixation des points
	for idxcoureur = 0, tMatrice_Ranking:GetNbRows() -1 do
		code_coureur = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
		local code_epreuve = -1;
		if i == 0 then
			code_epreuve = tMatrice_Ranking:GetCellInt('Code_epreuve', idxcoureur);
		end
		
		if code_coureur == code_coureur_pour_debug then
			adv.Alert('---- // Calculer, on est dans le coureur pour debug : '..tMatrice_Ranking:GetCell('Identite', idxcoureur));
		end
		if matrice.texteComiteOrigine == 'Oui' and (tMatrice_Ranking:GetCell('Comite', idxcoureur) == 'EQ' or tMatrice_Ranking:GetCell('Comite', idxcoureur) == 'CNE') then
			local comite = GetComiteOrigine(code_coureur);
			tMatrice_Ranking:SetCell('Comite', idxcoureur, comite); 
		end
		tMatrice_Ranking:SetCell('Pts_inscription', idxcoureur, -1); 
		tMatrice_Ranking:SetCell('Clt_inscription', idxcoureur, -1); 
		tMatrice_Ranking:SetCell('Analyse_groupe', idxcoureur, 999);
		for i = 1, 5 do
			tMatrice_Ranking:SetCell('Analyse'..i, idxcoureur, -1);
		end
		local pts1 = -1; local pts2 = -1;
		if panel_name == 'printanalyse' then
			GetPtsListe(code_coureur, 3, idxcoureur);
		end
		if matrice.comboListe1 and matrice.comboListe1Classement then
			GetPtsListe(code_coureur, 1, idxcoureur);
		end
		if matrice.comboListe2 and matrice.comboListe2Classement then
			GetPtsListe(code_coureur, 2, idxcoureur);
		end
		if tMatrice_Ranking:GetCellDouble('Pts_liste2', idxcoureur) >= 0 then
			tMatrice_Ranking:SetCell('Delta', idxcoureur, tMatrice_Ranking:GetCellDouble('Pts_liste2', idxcoureur) - tMatrice_Ranking:GetCellDouble('Pts_liste1', idxcoureur));
		end
		coursesData = {};		-- table LUA des données des courses du coureur. Pour chaque course on fait un table.insert. à la manche, il y a autant de ligne que de manches en tout.
		for idxcourse = 1, #matrice.course do 
			if code_coureur == code_coureur_pour_debug then
				adv.Alert('\n--------Traitement de la course '..idxcourse..' ------- matrice.course['..idxcourse..'].Prendre = '..matrice.course[idxcourse].Prendre);
				adv.Alert('course '..idxcourse..', GetCell du temps = '..tMatrice_Ranking:GetCell('Tps'..idxcourse, idxcoureur));
			end
			raceData = {};			-- tableau associatif des données de la course en cours pour un coureur.
			local discipline = matrice.course[idxcourse].Discipline;	-- discipline réelle de la course : CS pour un combi saut
			raceData.Bloc = matrice.course[idxcourse].Bloc;
			-- local prendre_pour_cette_course = matrice['comboPrendreBloc'..raceData.Bloc];
			local prendre_pour_le_bloc = matrice['comboPrendreBloc'..raceData.Bloc];
			local prendre_pour_cette_course = matrice.course[idxcourse].Prendre;
			raceData.Discipline_alpine = matrice.course[idxcourse].Discipline_alpine;	-- NB contient la discipline alpine d'un combi saut
			raceData.Tps = tMatrice_Ranking:GetCellInt('Tps'..idxcourse, idxcoureur, -600); -- absent par défaut
			if raceData.Tps == -1 then raceData.Tps = -600; end
			raceData.Clt = tMatrice_Ranking:GetCellInt('Clt'..idxcourse, idxcoureur, -1);	-- = -1 par defaut
			raceData.Pts = matrice.defaut_point;
			raceData.Bestrun = -1;
			raceData.Bestclt = -1;
			raceData.Bestpts = matrice.defaut_point;
			raceData.Runs = {};
			tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, -1);
			tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, -1);
			tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, -1);
			tMatrice_Ranking:SetCell('Tps'..idxcourse..'_diff', idxcoureur, -1);
			--Tps pour absent = -600, Abd = -500, Dsq = -800 ou NT = -1
			-- on vérifie qu'un coureur n'ait pas été ajouté sur la course (sans dossard). Cas d'un absent pour lequel on veut lui accorder des points place.
			if type(ajouter[idxcourse][code_coureur]) == 'table' and string.find(matrice.comboTypePoint, 'place') then
				raceData.Tps = 1;
				raceData.Clt = 100000;
				raceData.Bestclt = 100000;
				raceData.Bestrun = 1;
				raceData.Bestpts = ajouter[idxcourse][code_coureur].Pts;
				raceData.Pts = ajouter[idxcourse][code_coureur].Pts;
				raceData.PtsTotal = ajouter[idxcourse][code_coureur].Pts;
				tMatrice_Ranking:SetCell('Tps'..idxcourse, idxcoureur, raceData.Tps);					
				tMatrice_Ranking:SetCell('Clt'..idxcourse, idxcoureur, raceData.Clt);					
				tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.Pts);					
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.Pts);					
				tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, raceData.Bestrun);					
				tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, raceData.Bestclt);					
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, raceData.Bestpts);
			end
			if discipline ~= 'CS' then
				if raceData.Tps < 0 then
					if matrice.comboTpsDuDernier == 'Oui' then
						raceData.Tps = matrice.course[idxcourse].Last_time;
						raceData.Clt = matrice.course[idxcourse].Last_clt + 1;
						tMatrice_Ranking:SetCell('Clt'..idxcourse, idxcoureur, raceData.Clt);
						if code_coureur == code_coureur_pour_debug then
							adv.Alert(' ////////////////////////////////////');
							adv.Alert('/////  course '..idxcourse..', raceData.Tps = '..raceData.Tps..', matrice.numMalusAbdDsq = '..matrice.numMalusAbdDsq..', matrice.numMalusAbs = '..matrice.numMalusAbs);
						end
						if raceData.Tps == -500 or raceData.Tps == -800 then
							if matrice.numMalusAbdDsq < 10 then -- on rajoute des secondes
								raceData.Tps = raceData.Tps + (matrice.numMalusAbdDsq * 1000);
							end
						end
						if raceData.Tps == -600 then
							if matrice.numMalusAbs < 10 then -- on rajoute des secondes
								raceData.Tps = raceData.Tps + (matrice.numMalusAbdDsq * 1000);
							end
						end
						if matrice.comboTypePoint == 'Points course' then
							raceData.Pts = GetPtsCourse(idxcourse, raceData.Tps, matrice.course[idxcourse].Best_time, matrice.course[idxcourse].Facteur_f);
							if raceData.Tps == -500 or raceData.Tps == -800 then
								if matrice.numMalusAbdDsq >= 10 then	-- on rajoute des points course
									raceData.Pts = raceData.Pts + matrice.numMalusAbdDsq;
								end
							elseif raceData.Tps == -600 then
								if matrice.numMalusAbs >= 10 then	-- on rajoute des points course
									raceData.Pts = raceData.Pts + matrice.numMalusAbs;
								end
							end
							if code_coureur == code_coureur_pour_debug then
								adv.Alert(' 1 - course '..idxcourse..', raceData.Tps = '..raceData.Tps);
							end
						end
						tMatrice_Ranking:SetCell('Tps'..idxcourse, idxcoureur, raceData.Tps);
					end
				end
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général" : on traite tout comme des manches
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Deux meilleures manches sur x"
				if raceData.Tps > 0 then
					if type(ajouter[idxcourse][code_coureur]) == 'nil' then	-- on peut calculer les points
						local diff = raceData.Tps - matrice.course[idxcourse].Best_time;
						tMatrice_Ranking:SetCell('Tps'..idxcourse..'_diff', idxcoureur, diff);
						if code_coureur == code_coureur_pour_debug then
							adv.Alert(' //////// raceData.Tps > 0  //////////');
							adv.Alert('course '..idxcourse..', raceData.Tps = '..raceData.Tps..', raceData.Clt = '..raceData.Clt..', best_time = '..matrice.course[idxcourse].Best_time..', diff = '..diff);
						end
						if string.find(matrice.comboTypePoint, 'place') then  
							raceData.Pts = GetPointPlace(raceData.Clt, matrice.course[idxcourse].Grille);
							
							raceData.Pts = raceData.Pts * matrice.course[idxcourse].Coef_course / 100;
							raceData.Pts  = CorrectionPtsPlace(idxcourse, matrice.coefReduction, raceData.Pts) 
						else
							raceData.Pts = GetPtsCourse(idxcourse, raceData.Tps, matrice.course[idxcourse].Best_time, matrice.course[idxcourse].Facteur_f);
						end
						if matrice['coefPourcentageMaxiBloc'..matrice.course[idxcourse].Bloc] and  matrice['coefPourcentageMaxiBloc'..matrice.course[idxcourse].Bloc] > 0 then
							if raceData.Tps > matrice.course[idxcourse].Tps_maxi then
								if matrice.debug == true then
									adv.Alert('raceData.Tps > matrice.course[idxcourse].Tps_maxi');
								end						
								raceData.Pts  = matrice.defaut_point ;
							end
						end
						tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.Pts);
						if matrice.course[idxcourse].Nombre_de_manche == 1 then
							tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.Pts);
							tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.Pts);
							tMatrice_Ranking:SetCell('Pts'..idxcourse..'_run1', idxcoureur, raceData.Pts);
						end
					else
						local diff = 0;
						tMatrice_Ranking:SetCell('Tps'..idxcourse..'_diff', idxcoureur, diff);
						if code_coureur == code_coureur_pour_debug then
							adv.Alert(' ***********     ////////////     **********');
							adv.Alert('course '..idxcourse..', raceData.Tps = '..raceData.Tps..', raceData.Clt = '..raceData.Clt..', best_time = '..matrice.course[idxcourse].Best_time..', diff = '..diff);
						end
						tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.Pts);
						tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.Pts);
					end
				end
				if (string.find(prendre_pour_cette_course, '3') and matrice.course[idxcourse].Nombre_de_manche > 1) then
					if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
						adv.Alert('	\n-- table.insert(coursesData général comme une manche : Ordre = '..matrice.course[idxcourse].Ordre..', Run = 0, Pts = '..raceData.Pts);
					end
					table.insert(coursesData, {Code = matrice.course[idxcourse].code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
						Type = 'Manche', Bloc = matrice.course[idxcourse].Bloc, Discipline = matrice.course[idxcourse].Discipline, Tps = raceData.Tps, Prise = 0,
						Clt = raceData.Clt, Pts = raceData.Pts , MaxiPtsRun = 0, Run = 0, BestRun = 0, 
						BestClt = raceData.Clt, BestPts =  0, PtsTotal = raceData.Pts, NbManches = 0, Prendre = matrice.course[idxcourse].Prendre});
				end
			else	-- on est dans un combi saut
				if raceData.Tps > 0 then	-- on peut calculer les points
					if string.find(matrice.comboTypePoint, 'place') then  
						raceData.Pts = GetPointPlace(raceData.Clt, matrice.course[idxcourse].Grille);
						if matrice.numPtsPresence then
							raceData.Pts = raceData.Pts + matrice.numPtsPresence;
						end
						raceData.PtsTotal = raceData.Pts;
						tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.Pts);
						tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.Pts);
					end
				end
			end
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Meilleure manche de la course"
			runData = {};
			raceData.Bestclt = -1;
			raceData.Bestpts = matrice.defaut_point;
			-- if raceData.Tps > 0 and matrice.prendre_manche == false then
				-- raceData.Bestrun = 1;
				-- raceData.Bestclt = raceData.Clt;
				-- raceData.Bestpts = raceData.Pts;
			-- end
			if discipline ~= 'CS' then
-- 				if matrice.prendre_manche == true or string.find(prendre_pour_cette_course, '2') then
					local diffrun = '';
					tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, -1);					
					tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, -1);					
					tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, -1);
					for idxrun = 1, matrice.course[idxcourse].Nombre_de_manche do
						local diff_maxi = tMatrice_Courses:GetCellInt('Diff_maxi_m'..idxrun, idxcourse-1);
						tMatrice_Ranking:SetCell('Pts'..idxcourse..'_run'..idxrun, idxcoureur, -1);
						runData[idxrun] = {};
						runData[idxrun].Run = idxrun;
						runData[idxrun].Pts = matrice.defaut_point;
						runData[idxrun].Tps = tMatrice_Ranking:GetCellInt('Tps'..idxcourse..'_run'..idxrun, idxcoureur, -1);
						-- if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
							-- adv.Alert('\nfor idxrun = 1...  course '..idxcourse..', runData['..idxrun..'].Tps = '..runData[idxrun].Tps); 
							-- adv.Alert('-- course '..idxcourse..' run '..idxrun..', diff_maxi = '..diff_maxi)
						-- end
						if runData[idxrun].Tps < 0 then
							if runData[idxrun].Tps ~= -500 and runData[idxrun].Tps ~= -800 then
								runData[idxrun].Tps = -600;
								tMatrice_Ranking:SetCell('Tps'..idxcourse..'_run'..idxrun, idxcoureur, -600);
							end
						end
						runData[idxrun].Clt = tMatrice_Ranking:GetCellInt('Clt'..idxcourse..'_run'..idxrun, idxcoureur);
						matrice.course[idxcourse][idxrun] = {};
						if idxcoureur == 0 and idxrun == 1 and string.find(matrice.comboTypePoint, 'place') then  
							matrice.course[idxcourse][1].MaxiPts = GetPointPlace(1, matrice.course[idxcourse].Grille);
							matrice.course[idxcourse][1].MaxiPts = matrice.course[idxcourse][1].MaxiPts * matrice.course[idxcourse].Coef_manche / 100;
						end		
						if runData[idxrun].Tps > 0 then	-- on peut calculer les points des manches
							local best_time = tMatrice_Courses:GetCellInt('Best_time_m'..idxrun, idxcourse -1);
							diffrun = runData[idxrun].Tps - best_time;
							tMatrice_Ranking:SetCell('Tps'..idxcourse..'_run'..idxrun..'_diff', idxcoureur, diffrun);
							if string.find(matrice.comboTypePoint, 'place') then   -- points place
								runData[idxrun].Pts = GetPointPlace(runData[idxrun].Clt, matrice.course[idxcourse].Grille);
								if code_coureur == code_coureur_pour_debug then
									adv.Alert(' passage 0 run '..idxrun..', Clt = '..runData[idxrun].Clt..', Pts = '..runData[idxrun].Pts); 
								end
								runData[idxrun].Pts = runData[idxrun].Pts * matrice.course[idxcourse].Coef_manche / 100;
								if code_coureur == code_coureur_pour_debug then
									adv.Alert(' passage 0 bis run '..idxrun..', Clt = '..runData[idxrun].Clt..', Pts = '..runData[idxrun].Pts); 
								end
								runData[idxrun].Pts  = CorrectionPtsPlace(idxcourse, matrice.coefReduction, runData[idxrun].Pts) 
								if code_coureur == code_coureur_pour_debug then
									adv.Alert(' passage 1 run '..idxrun..', Clt = '..runData[idxrun].Clt..', Pts = '..runData[idxrun].Pts); 
								end
								if matrice['coefPourcentageMaxiBloc'..matrice.course[idxcourse].Bloc] and matrice['coefPourcentageMaxiBloc'..matrice.course[idxcourse].Bloc] > 0 and diffrun > 0 then
									if diffrun > diff_maxi then
										if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
											adv.Alert('passage 4 diffrun = '..diffrun..', diff_maxi = '..diff_maxi); 
										end
										runData[idxrun].Pts = matrice.defaut_point;
									end
								end
								if runData[idxrun].Pts > raceData.Bestpts then
									raceData.Bestrun = idxrun;
									raceData.Bestclt = runData[idxrun].Clt;
									raceData.Bestpts = runData[idxrun].Pts;
								end
							else
								runData[idxrun].Pts = GetPtsCourse(idxcourse, runData[idxrun].Tps, best_time, matrice.course[idxcourse].Facteur_f);
								if runData[idxrun].Pts < raceData.Bestpts then
									raceData.Bestrun = idxrun;
									raceData.Bestclt = runData[idxrun].Clt;
									raceData.Bestpts = runData[idxrun].Pts;
								end
							end
							-- if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
								-- adv.Alert(' \ntpsrun > 0, course '..idxcourse..', runData['..idxrun..'].Tps = '..runData[idxrun].Tps..', tps dans Matrice_Ranking = '..tMatrice_Ranking:GetCellInt('Tps'..idxcourse..'_run'..idxrun, idxcoureur)..', runData['..idxrun..'].Pts = '..runData[idxrun].Pts); 
							-- end
							tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, raceData.Bestrun);
							tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, raceData.Bestclt);
							tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, raceData.Bestpts);
							tMatrice_Ranking:SetCell('Pts'..idxcourse..'_run'..idxrun, idxcoureur, runData[idxrun].Pts);
							-- tMatrice_Ranking:SetCell('Txt_tps'..idxcourse..'_run'..idxrun, idxcoureur, tMatrice_Ranking:GetCell('Tps'..idxcourse..'_run'..idxrun, idxcoureur));
						elseif runData[idxrun].Tps == -500 or runData[idxrun].Tps == -800 or runData[idxrun].Tps == -600 then
							runData[idxrun].Pts = matrice.defaut_point;
							if matrice.comboTpsDuDernier == 'Oui' then
								runData[idxrun].Clt = last_clt + 1;
								tMatrice_Ranking:SetCell('Clt'..idxcourse..'_run'..idxrun, idxcoureur, runData[idxrun].Clt);
								if runData[idxrun].Tps == -500 or runData[idxrun].Tps == -800 then
									runData[idxrun].Tps = last_time;
									if matrice.numMalusAbdDsq < 10 then -- malus en secondes
										runData[idxrun].Tps = runData[idxrun].Tps + (matrice.numMalusAbdDsq * 1000);
									end
									runData[idxrun].Pts = GetPtsCourse(idxcourse, runData[idxrun].Tps, best_time, matrice.course[idxcourse].Facteur_f);
									if matrice.numMalusAbdDsq >= 10 then -- malus en points
										runData[idxrun].Pts = runData[idxrun].Pts + matrice.numMalusAbdDsq;
									end
								else	-- Abs
									runData[idxrun].Tps = last_time;
									if matrice.numMalusAbs < 10 then	-- malus en secondes
										runData[idxrun].Tps = runData[idxrun].Tps + (matrice.numMalusAbs * 1000);
									end
									runData[idxrun].Pts = GetPtsCourse(idxcourse, runData[idxrun].Tps, best_time, matrice.course[idxcourse].Facteur_f);
									if matrice.numMalusAbs >= 10 then
										runData[idxrun].Pts = runData[idxrun].Pts + matrice.numMalusAbs;
									end
								end
								diffrun = runData[idxrun].Tps - best_time;
								tMatrice_Ranking:SetCell('Tps'..idxcourse..'_run'..idxrun..'_diff', idxcoureur, runData[idxrun].Tps - best_time);
								tMatrice_Ranking:SetCell('Pts'..idxcourse..'_run'..idxrun, idxcoureur, runData[idxrun].Pts);
								-- if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
									-- adv.Alert('tpsrun < 0, course '..idxcourse..', runData['..idxrun..'].Tps = '..tostring(runData[idxrun].Tps)..', tps dans Matrice_Ranking = '..tMatrice_Ranking:GetCellInt('Tps'..idxcourse..'_run'..idxrun, idxcoureur)..', runData['..idxrun..'].Pts = '..tostring(runData[idxrun].Pts)); 
								-- end
							end
						end
						runData[idxrun].Tps = tMatrice_Ranking:GetCellInt('Tps'..idxcourse..'_run'..idxrun, idxcoureur, -600);
						runData[idxrun].Clt = tMatrice_Ranking:GetCellInt('Clt'..idxcourse..'_run'..idxrun, idxcoureur, -1);		
						-- if runData[idxrun].Tps > 0 then
							-- tMatrice_Ranking:SetCell('Txt_tps'..idxcourse..'_run'..idxrun, idxcoureur, tMatrice_Ranking:GetCell('Tps'..idxcourse..'_run'..idxrun, idxcoureur));
						-- end
						if matrice.numTypeCritere > 2 or (string.find(prendre_pour_cette_course, '2') or string.find(prendre_pour_cette_course, '3')) then
							if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
								adv.Alert('	-- table.insert(coursesData numtypecritere > 2 ou à la manche ou idem plus général : Ordre = '..matrice.course[idxcourse].Ordre..', Run = '..idxrun..', Pts = '..runData[idxrun].Pts);
							end
							table.insert(coursesData, {Code = matrice.course[idxcourse].code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
								Type = 'Manche', Bloc = matrice.course[idxcourse].Bloc, Discipline = matrice.course[idxcourse].Discipline, Tps = runData[idxrun].Tps, Prise = 0,
								Clt = runData[idxrun].Clt, Pts = runData[idxrun].Pts , MaxiPtsRun = runData[idxrun].MaxiPtsRun, Run = idxrun, BestRun = raceData.Bestrun, 
								BestClt = runData[idxrun].Clt, BestPts = runData[idxrun].Pts, PtsTotal = runData[idxrun].Pts, NbManches = matrice.course[idxcourse].Nombre_de_manche, Prendre = matrice.course[idxcourse].Prendre});
						end

						-- if matrice.course[idxcourse].Manche == 'Oui' then
							-- if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
								-- adv.Alert('	-- table.insert(coursesData manche sèche : Ordre = '..matrice.course[idxcourse].Ordre..', Run = '..idxrun..', Pts = '..runData[idxrun].Pts);
							-- end
							-- table.insert(coursesData, {Code = matrice.course[idxcourse].code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
								-- Type = 'Manche', Bloc = matrice.course[idxcourse].Bloc, Discipline = matrice.course[idxcourse].Discipline, Tps = runData[idxrun].Tps, Prise = 0,
								-- Clt = runData[idxrun].Clt, Pts = runData[idxrun].Pts , MaxiPtsRun = runData[idxrun].MaxiPtsRun, Run = idxrun, BestRun = raceData.Bestrun, 
								-- BestClt = runData[idxrun].Clt, BestPts = runData[idxrun].Pts, PtsTotal = runData[idxrun].Pts, NbManches = matrice.course[idxcourse].Nombre_de_manche, Prendre = matrice.course[idxcourse].Prendre});
						-- end
					end
-- 				end
				if matrice.course[idxcourse].Nombre_de_manche == 1 and matrice.course[idxcourse].Manche == 'Non' then
					raceData.Bestrun = -1;
					raceData.Bestclt = -1;
					raceData.Bestpts = -1;
				end
					
					
				if raceData.Bestrun > 0 then
					tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, raceData.Bestrun);					
					tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, raceData.Bestclt);					
					tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, raceData.Bestpts);					
				else
					tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, -1);					
					tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, -1);					
					tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, -1);
				end
				if type(ajouter[idxcourse][code_coureur]) ~= 'table' then
					raceData.PtsTotal = raceData.Pts;
					tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.PtsTotal);
					if matrice.course[idxcourse].Nombre_de_manche == 1 then
						tMatrice_Ranking:SetCell('Pts'..idxcourse, idxcoureur, raceData.PtsTotal);
					end
				end
				-- if string.find(matrice.course[idxcourse].Prendre, '2') or string.find(matrice.course[idxcourse].Prendre, '3') then
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Meilleure manche de la course"
				raceData.Runs = runData;
				if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
					adv.Alert('	-- avant SetPtsTotalCourse, Ordre = '..matrice.course[idxcourse].Ordre..', PtsTotal = '..raceData.PtsTotal);
				end
				raceData.PtsTotal = SetPtsTotalCourse(idxcourse, idxcoureur);
				if code_coureur == code_coureur_pour_debug or idxcoureur == -1 then
					adv.Alert('	-- après SetPtsTotalCourse, Ordre = '..matrice.course[idxcourse].Ordre..', PtsTotal = '..raceData.PtsTotal);
				end
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.PtsTotal);
				-- if string.find(prendre_pour_cette_course, '1') or string.find(prendre_pour_cette_course, '3') or  string.find(prendre_pour_cette_course, '4') or  string.find(prendre_pour_cette_course, '5') or string.find(prendre_pour_cette_course, '6') or string.find(prendre_pour_cette_course, '7') then
				if matrice.course[idxcourse].Manche ~= 'Oui' then
					if string.find(prendre_pour_cette_course, '1') or string.find(prendre_pour_cette_course, '4') or  string.find(prendre_pour_cette_course, '5') or string.find(prendre_pour_cette_course, '6') or string.find(prendre_pour_cette_course, '7') then
						table.insert(coursesData, {Code = matrice.course[idxcourse].Code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
							Type = 'Course', Bloc = matrice.course[idxcourse].Bloc, Discipline = matrice.course[idxcourse].Discipline, Tps = raceData.Tps, Prise = 0;
							Clt = raceData.Clt, Pts = raceData.Pts, MaxiPtsTotal = matrice.course[idxcourse].MaxiPts, BestRun = raceData.Bestrun, Run = 0,
							Runs = raceData.Runs, BestClt = raceData.Bestclt, BestPts = raceData.Bestpts, PtsTotal = raceData.PtsTotal, NbManches = matrice.course[idxcourse].Nombre_de_manche, Prendre = matrice.course[idxcourse].Prendre});
					end
				end
				tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, raceData.Bestrun);					
				tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, raceData.Bestclt);					
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, raceData.Bestpts);					

			else	-- combi saut - manche 1 = saut, manche 2 = manche 
				raceData.Pts = GetPointPlace(raceData.Clt, matrice.course[idxcourse].Grille);
				raceData.PtsTotal = raceData.Pts;
				raceData.Bestrun = 1;
				raceData.Bestclt = 1;
				raceData.Bestpts = 1;
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_total', idxcoureur, raceData.PtsTotal);
				tMatrice_Ranking:SetCell('Run'..idxcourse..'_best', idxcoureur, 1);					
				tMatrice_Ranking:SetCell('Clt'..idxcourse..'_best', idxcoureur, 1);					
				tMatrice_Ranking:SetCell('Pts'..idxcourse..'_best', idxcoureur, 1);
				table.insert(coursesData, {Code = matrice.course[idxcourse].Code, Ordre = matrice.course[idxcourse].Ordre, Obligatoire = matrice.course[idxcourse].Obligatoire, 
					Type = 'Course', Bloc = matrice.course[idxcourse].Bloc, Discipline = 'CS', Tps = raceData.Tps, Prise = 0,
					Clt = raceData.Clt, Pts = raceData.PtsTotal, MaxiPts = raceData.MaxiPts, BestRun = raceData.Bestrun, 
					BestClt = raceData.Bestclt, BestPts = raceData.Bestpts, PtsTotal = raceData.PtsTotal, NbManches = matrice.course[idxcourse].Nombre_de_manche, Prendre = matrice.course[idxcourse].Prendre})
			end
		end
		-- fin du parcours des courses
		if code_coureur == code_coureur_pour_debug then
			adv.Alert('\n /// taille de coursesData = '..#coursesData..'///\n');
		end
		
		if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
			adv.Alert('avant SetPtsTotalMatrice, Snapshot Matrice_Ranking_'..code_coureur_pour_debug..'.db3');
			tMatrice_Ranking:Snapshot('Matrice_Ranking_'..code_coureur_pour_debug..'.db3');
		end
		ptsbloc1, ptsmatrice = SetPtsTotalMatrice(idxcoureur, coursesData);
		if tMatrice_Ranking:GetCell('Code_coureur', idxcoureur) == code_coureur_pour_debug then
			adv.Alert('après SetPtsTotalMatrice, ptsbloc1 = '..ptsbloc1..', ptsmatrice = '..ptsmatrice);
		end
		tMatrice_Ranking:SetCell('Pts_bloc1', idxcoureur, ptsbloc1);
		tMatrice_Ranking:SetCell('Pts', idxcoureur, ptsmatrice);
	end
	-- on vérifie que les coureurs correspondent aux critères sinon on les enlève
	if matrice.comboGarderInfQuota == 'Non' or matrice.numPtsMaxi < 9999 or matrice.numPtsMini > 0 then
		for idxcoureur = tMatrice_Ranking:GetNbRows() -1 , 0, -1 do
			local delete = false;
			if tMatrice_Ranking:GetCellDouble('Pts', idxcoureur) <= 0 then
				delete = true;
			end
			if delete == false then
				local pts = tMatrice_Ranking:GetCellDouble('Pts', idxcoureur);
				if string.find(matrice.comboTypePoint, 'place') then -- points place
					if matrice.comboGarderInfQuota == 'Non' then
						if pts == matrice.defaut_point then
							delete = true;
						end
					end
					if matrice.numPtsMini > 0 and pts < matrice.numPtsMini then
						delete = true;
					end
				else
					if pts > matrice.defaut_point then
						delete = true;
					end
					if matrice.numPtsMaxi > 0 and pts > matrice.numPtsMaxi then
						delete = true;
					end
				end
			end
			if delete == true then
				tMatrice_Ranking:RemoveRowAt(idxcoureur);
			end
		end
	end
	-- tMatrice_Ranking:Snapshot('tMatrice_Ranking.db3');
	if matrice.comboRecalculFiltrePoints == 'Non' then
		if matrice.comboListe0:len() > 1 then
			if matrice.numPtsBas > 0 or matrice.numPtsHaut > 0 then
				BuildClassementListe(matrice.comboListe0, 0);
				local delete = false; 
				for idxcoureur = tMatrice_Ranking:GetNbRows() -1, 0, -1 do
					local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', idxcoureur);
					local nom = tMatrice_Ranking:GetCell('Identite', idxcoureur);
					GetPtsListe(code_coureur, 0, idxcoureur);
					local pts = tMatrice_Ranking:GetCellDouble('Pts_last_discipline', idxcoureur, -1);
					delete = false;
					if matrice.numPtsBas > 0 and pts < matrice.numPtsBas then
						delete = true;
					end
					if matrice.numPtsHaut > 0 and pts > matrice.numPtsHaut then
						delete = true;
					end
					if delete == true then
						tMatrice_Ranking:RemoveRowAt(idxcoureur);
					end
				end
			end
		end
	end

	if string.find(matrice.comboTypePoint, 'place') then
		if matrice.bloc2 == true then
			tMatrice_Ranking:SetRanking('Clt_bloc1', 'Pts_bloc1 DESC', '');
		end
		tMatrice_Ranking:SetRanking('Clt', 'Pts DESC', '');
	else
		if matrice.bloc2 == true then
			tMatrice_Ranking:SetRanking('Clt_bloc1', 'Pts_bloc1', '');
		end
		tMatrice_Ranking:SetRanking('Clt', 'Pts', '');
	end
	if matrice.typeTirage then
		OnCreateCourse();
		app.GetAuiFrame():MessageBox(
			"Création de la course n° "..matrice.code_inscription.." OK !!!",
			"Création de la course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
			) 
	end
	SetPtsMaxiBloc1();
	matrice.findescalculs = true;
end

function GetCodeEpreuve(code_evenement, code_coureur)
	local code_epreuve = 1;
	local fichier_transfert = '';
	local filter = '';
	tEpreuve = base:TableLoad(tEpreuve, 'Select * From Epreuve Where Code_evenement = '..code_evenement..' Order By Code_epreuve');
	tRanking = base.CreateTableRanking({code_evenement = code_evenement});
	-- adv.Alert('pour le code_evenement = '..code_evenement..', code_coureur = '..code_coureur..', taille de tRanking = '..tostring(tRanking:GetNbRows()));
	if matrice.Cle_filtrage then
		filter = matrice.Cle_filtrage;
		if not string.find(filter,'Sexe') then
			filter = filter.." and $(Sexe):In('"..matrice.comboSexe.."')";
		end
	else
		filter = "$(Sexe):In('"..matrice.comboSexe.."')";
	end
	tRanking:Filter(filter, true);
	code_epreuve = tRanking:GetCellInt('Code_epreuve', 0);
	fichier_transfert = tEpreuve:GetCell('Fichier_transfert', code_epreuve - 1)
	-- tRanking:Snapshot('tRanking_'..code_evenement..'.db3');
	tRanking:Delete();
	return code_epreuve, fichier_transfert;
end

function OnPrintAnalyse()
	-- Creation du Report
	if matrice.debug == true then
		adv.Alert("OnPrintAnalyse - Snapshot('Matrice_Ranking_avant_print.db3')");
		tMatrice_Ranking:Snapshot('Matrice_Ranking_avant_print.db3');
	end
	
	ligne_titre = 'Analyse des performances du circuit sur les classements obtenus.\nLes points de la liste '..matrice.analyseGaucheListe..' obtenus en discipline "'..matrice.analyseGaucheDiscipline..'"\n'..
				'ainsi que le classement mondial sont affichés à titre d\'information.';

	if matrice.TitreAdd then
		matrice.TitreAdd = string.gsub(matrice.TitreAdd, 'Classement', 'Analyse du circuit');
		ligne_titre = ligne_titre..matrice.TitreAdd;
	else
		ligne_titre = ligne_titre;
	end
	if matrice.next == false then
		report = wnd.LoadTemplateReportXML({
			xml = './challenge/matrice.xml',
			node_name = 'root/panel',
			node_attr = 'id',
			node_value = 'printanalyse',
			title = 'Analyse du circuit',
			base = base,
			body = tMatrice_Ranking,
			layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
			margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
			margin_first_left = 100,
			margin_first_right = 100,
			margin_first_bottom = 100,
			margin_top = math.floor(matrice.texteMargeHaute2 * 100),
			margin_left = 100, 
			margin_right = 100,
			margin_bottom = 100,
			paper_orientation = 'landscape',
			params = {Titre = matrice.Titre, Version = script_version, Code_evenement = matrice.code_evenement, Liste = matrice.analyseGaucheListe, Discipline = matrice.last_discipline, LigneTitre = ligne_titre}
		});
	else
		if not report then
			report = wnd.LoadTemplateReportXML({
				xml = './challenge/matrice.xml',
				node_name = 'root/panel',
				node_attr = 'id',
				node_value = 'printanalyse',
				title = 'Analyse du circuit',
				base = base,
				body = tMatrice_Ranking,
				layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
				margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
				margin_first_left = 100,
				margin_first_right = 100,
				margin_first_bottom = 100,
				margin_top = math.floor(matrice.texteMargeHaute2 * 100),
				margin_left = 100, 
				margin_right = 100,
				margin_bottom = 100,
				paper_orientation = 'landscape',
				params = {Titre = matrice.Titre, Version = script_version, Code_evenement = matrice.code_evenement, Liste = matrice.analyseGaucheListe, Discipline = matrice.last_discipline, LigneTitre = ligne_titre}
			});
		end
		editor = report:GetEditor();
		editor:PageBreak(); -- Saut de Page entre les 2 éditions ...
		wnd.LoadTemplateReportXML({
			xml = './challenge/matrice.xml',
			node_name = 'root/panel',
			node_attr = 'id',
			node_value = 'printanalyse',
			title = 'Analyse du circuit',
			report = report,
			base = base,
			body = tMatrice_Ranking,
			layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
			margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
			margin_first_left = 100,
			margin_first_right = 100,
			margin_first_bottom = 100,
			margin_top = math.floor(matrice.texteMargeHaute2 * 100),
			margin_left = 100, 
			margin_right = 100,
			margin_bottom = 100,
			paper_orientation = 'landscape',
			params = {Titre = matrice.Titre, Version = script_version, Code_evenement = matrice.code_evenement, Liste = matrice.analyseGaucheListe, Discipline = matrice.last_discipline, LigneTitre = ligne_titre}
		});
	end
end

function SetClassementCoureur()
	tMatrice_Ranking:OrderBy('Clt');
	local cmd = 'Delete From Classement_Coureur Where Type_classement = "NATU16" And Pen = "'..matrice.comboSexe..'"';
	base:Query(cmd);
	for i = 0, tMatrice_Ranking:GetNbRows() -1 do
		local clt = tMatrice_Ranking:GetCellInt('Clt', i);
		if clt > 30 then
			break;
		end
		local row = tClassement_Coureur:AddRow()
		tClassement_Coureur:SetCell('Code_coureur', row, tMatrice_Ranking:GetCell('Code_coureur', i));
		tClassement_Coureur:SetCell('Type_classement', row, 'NATU16');
		tClassement_Coureur:SetCell('Code_liste', row, 1);
		tClassement_Coureur:SetCell('Pts', row, tMatrice_Ranking:GetCellDouble('Pts', i));
		tClassement_Coureur:SetCell('Clt', row, tMatrice_Ranking:GetCellInt('Clt', i));
		tClassement_Coureur:SetCell('Pen', row, matrice.comboSexe);
	end
	base:TableBulkInsert(tClassement_Coureur);
end

function OnPrint()
	if matrice.ecureuil == true then
		SetClassementCoureur()
	end
	if matrice.debug == false then
		for i = tMatrice_Ranking:GetNbColumns() -1, 0, -1 do
			local colname = tMatrice_Ranking:GetColumnName(i);
			if string.find(colname, 'prise') or string.find(colname, 'Analyse') then
				tMatrice_Ranking:RemoveColumnAt(i);
			end
			if not matrice.bloc2 then 
				if string.find(colname, 'bloc') then
					tMatrice_Ranking:RemoveColumnAt(i);
				end
			end
			if not matrice.comboListe1 or tonumber(matrice.comboListe1) == nil then
				if string.find(colname, 'liste1') then
					tMatrice_Ranking:RemoveColumnAt(i);
				end
			end
			if not matrice.comboListe2 then
				if string.find(colname, 'liste2') then
					tMatrice_Ranking:RemoveColumnAt(i);
				end
				if string.find(colname, 'Delta') then
					tMatrice_Ranking:RemoveColumnAt(i);
				end
			end
			if not matrice.typeTirage then
				if string.find(colname, '_inscription') then
					tMatrice_Ranking:RemoveColumnAt(i);
				end
			end
		end
	end
	if matrice.comboTriSortie == 'Classement' then
		tMatrice_Ranking:OrderBy('Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Année et classement' then
		tMatrice_Ranking:OrderBy('An DESC, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Catégorie et classement' then
		tMatrice_Ranking:OrderBy('Categ, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Comité et classement' then
		tMatrice_Ranking:OrderBy('Comite, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Club et classement' then
		tMatrice_Ranking:OrderBy('Club, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Nation et classement' then
		tMatrice_Ranking:OrderBy('Nation, Clt, Nb_depart DESC');
		tMatrice_Ranking:OrderBy('An, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Groupe et classement' then
		tMatrice_Ranking:OrderBy('Groupe, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Equipe et classement' then
		tMatrice_Ranking:OrderBy('Equipe, Clt, Nb_depart DESC');
	elseif matrice.comboTriSortie == 'Critère et classement' then
		tMatrice_Ranking:OrderBy('Critere, Clt, Nb_depart DESC');
	end
	-- Creation du Report
	if not matrice.comboOrientation or matrice.comboOrientation == 'Paysage' then
		matrice.comboOrientation = 'landscape';
	end
	if matrice.debug == true then
		adv.Alert("OnPrint - Snapshot('Matrice_Ranking_avant_print.db3')");
		tMatrice_Ranking:Snapshot('Matrice_Ranking_avant_print.db3');
		adv.Alert("\n\n les affichages suivant viennent du report !!");
	end
	for row = 0, tMatrice_Courses:GetNbRows() -1 do
		local code_evenement = tMatrice_Courses:GetCellInt('Code', row);
		local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', 0);
		local code_epreuve, fichier_transfert = GetCodeEpreuve(code_evenement, code_coureur);
		fichier_transfert = string.gsub(fichier_transfert, '%..*', '');
		tMatrice_Courses:SetCell('Codex', row, fichier_transfert);
	end
	tMatrice_Courses:OrderBy('Date_epreuve, Codex');
	-- tMatrice_Courses:Snapshot('tMatrice_Courses_avant_print.db3');

	local utf8 = true;
	matrice.comboOrientation = string.lower(matrice.comboOrientation);
	local txtcoefmaxi = 'Coef Maxi en plus du temps du premier pour marquer des points : ';
	if matrice.coefPourcentageMaxiBloc1 > 0 then
		txtcoefmaxi = txtcoefmaxi..matrice.coefPourcentageMaxiBloc1..' % / bloc 1';
	end
	matrice.criteres_bloc1 = matrice.criteres_bloc1 or '';
	matrice.criteres_bloc2 = matrice.criteres_bloc2 or '';
	if matrice.numTypeCritere then
		if matrice.numTypeCritere == 1 then
			if matrice.criteres_bloc1:len() < 10 then
				matrice.criteres_bloc1 = '';
			end
			if matrice.criteres_bloc2:len() < 10 then
				matrice.criteres_bloc2 = '';
			end
		else	
			if matrice.criteres_bloc1:len() < 20 then
				matrice.criteres_bloc1 = '';
			end
			if matrice.criteres_bloc2:len() < 20 then
				matrice.criteres_bloc2 = '';
			end
		end
	end
	if matrice.bloc2 and matrice.coefPourcentageMaxiBloc2 > 0 then
		if txtcoefmaxi:len() > 35 then
			txtcoefmaxi = txtcoefmaxi..'  -  '..matrice.coefPourcentageMaxiBloc2..' % / bloc 2';
		else
			txtcoefmaxi = txtcoefmaxi..matrice.coefPourcentageMaxiBloc2..' % / bloc 2';
		end
	end
	matrice.criteres_bloc2 = matrice.criteres_bloc2 or '';
	if matrice.criteres_bloc2:len() < 10 then
		matrice.criteres_bloc2 = '';
	end
	local pagelayer = '*';
	if matrice.texteImprimerLayer:len() > 0 then
		if string.find(matrice.texteImprimerLayerPage, '1') then
			pagelayer = '1';
		elseif string.find(matrice.texteImprimerLayerPage, '2') then
			pagelayer = '2';
		end
	end
	local separateur = '';
	matrice.penalisationsaut = matrice.penalisationsaut or '';
	local nbdepartmini = matrice.numDepartMini or -1;
	if matrice.TitreAdd then
		matrice.TitrePrn = matrice.TitrePrn..matrice.TitreAdd;
	else
		matrice.TitrePrn = matrice.Titre;
	end
		-- adv.Alert('\n\nOn passe dans Print !!!!!!!!!')
		-- for k,v in pairs(matrice.table_critere) do
			-- adv.Alert('Key '..k..'='..tostring(v));
			-- if type(v) == 'table' then
				-- for i,j in pairs(v) do
					-- adv.Alert('Key '..i..'='..tostring(j));
				-- end
			-- end
			-- adv.Alert('\n');
		-- end
	if matrice.next == false then
		report = wnd.LoadTemplateReportXML({
			xml = './challenge/matrice.xml',
			node_name = 'root/panel',
			node_attr = 'id',
			node_value = 'print',
			title = 'Edition du Challenge',
			base = base,
			body = tMatrice_Ranking,
			layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
			margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
			margin_first_left = 100,
			margin_first_right = 100,
			margin_first_bottom = 100,
			margin_top = math.floor(matrice.texteMargeHaute2 * 100),
			margin_left = 100, 
			margin_right = 100,
			margin_bottom = 100,
			paper_orientation = matrice.comboOrientation,
			params = {Titre = matrice.TitrePrn, Table_critere = matrice.table_critere, PenalisationSaut = matrice.penalisationsaut, FontSize = matrice.texteFontSize, Code_evenement = matrice.code_evenement, Version = script_version, Bloc2 = matrice.bloc2, ImprimerColonnes = matrice.imprimerColonnes, PrendreBloc1 = matrice.comboPrendreBloc1, ImprimerBloc1 = matrice.imprimerBloc1, ImprimerCombiSaut = matrice.imprimerCombiSaut, PrendreBloc2 = matrice.comboPrendreBloc2, ImprimerBloc2 = matrice.imprimerBloc2, CoursesIn = matrice.Evenement_selection, LastBloc1 = matrice.lastBloc1, Saison = matrice.Saison, Activite = matrice.comboActivite, Entite = matrice.comboEntite, AbdDsq = matrice.comboAbdDsq, TpsDernier = matrice.comboTpsDuDernier, Presentation = matrice.comboPresentationCourses, ImprimerHeader = matrice.texteImprimerHeader, TypePoint = matrice.comboTypePoint, Criteres1 = matrice.criteres_bloc1, Criteres2 = matrice.criteres_bloc2, PtsMaxiBloc1 = matrice.MaxiPtsBloc1, DepartMini = nbdepartmini, ParticipationMini = matrice.numMinimumArrivee, CoefMaxiBlocs = txtcoefmaxi}
		});
	else
		if not report then
			report = wnd.LoadTemplateReportXML({
				xml = './challenge/matrice.xml',
				node_name = 'root/panel',
				node_attr = 'id',
				node_value = 'print',
				title = 'Edition du Challenge',
				base = base,
				body = tMatrice_Ranking,
				layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
				margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
				margin_first_left = 100,
				margin_first_right = 100,
				margin_first_bottom = 100,
				margin_top = math.floor(matrice.texteMargeHaute2 * 100),
				margin_left = 100, 
				margin_right = 100,
				margin_bottom = 100,
				paper_orientation = matrice.comboOrientation,
				params = {Titre = matrice.TitrePrn, Table_critere = matrice.table_critere, PenalisationSaut = matrice.penalisationsaut, FontSize = matrice.texteFontSize, Code_evenement = matrice.code_evenement, Version = script_version, Bloc2 = matrice.bloc2, ImprimerColonnes = matrice.imprimerColonnes, PrendreBloc1 = matrice.comboPrendreBloc1, ImprimerBloc1 = matrice.imprimerBloc1, ImprimerCombiSaut = matrice.imprimerCombiSaut, PrendreBloc2 = matrice.comboPrendreBloc2, ImprimerBloc2 = matrice.imprimerBloc2, CoursesIn = matrice.Evenement_selection, LastBloc1 = matrice.lastBloc1, Saison = matrice.Saison, Activite = matrice.comboActivite, Entite = matrice.comboEntite, AbdDsq = matrice.comboAbdDsq, TpsDernier = matrice.comboTpsDuDernier, Presentation = matrice.comboPresentationCourses, ImprimerHeader = matrice.texteImprimerHeader, TypePoint = matrice.comboTypePoint, Criteres1 = matrice.criteres_bloc1, Criteres2 = matrice.criteres_bloc2, PtsMaxiBloc1 = matrice.MaxiPtsBloc1, DepartMini = nbdepartmini, ParticipationMini = matrice.numMinimumArrivee, CoefMaxiBlocs = txtcoefmaxi}
			});
		end
		editor = report:GetEditor();
		editor:PageBreak(); -- Saut de Page entre les 2 éditions ...
		wnd.LoadTemplateReportXML({
			xml = './challenge/matrice.xml',
			node_name = 'root/panel',
			node_attr = 'id',
			node_value = 'print',
			title = 'Edition du Challenge',
			report = report,
			base = base,
			body = tMatrice_Ranking,
			layers = {file = './edition/layer.perso.xml', id = matrice.texteImprimerLayer, page = pagelayer}, 
			margin_first_top = math.floor(matrice.texteMargeHaute1 * 100),
			margin_first_left = 100,
			margin_first_right = 100,
			margin_first_bottom = 100,
			margin_top = math.floor(matrice.texteMargeHaute2 * 100),
			margin_left = 100, 
			margin_right = 100,
			margin_bottom = 100,
			paper_orientation = matrice.comboOrientation,
			params = {Titre = matrice.TitrePrn, Table_critere = matrice.table_critere, PenalisationSaut = matrice.penalisationsaut, FontSize = matrice.texteFontSize, Code_evenement = matrice.code_evenement, Version = script_version, Bloc2 = matrice.bloc2, ImprimerColonnes = matrice.imprimerColonnes, PrendreBloc1 = matrice.comboPrendreBloc1, ImprimerBloc1 = matrice.imprimerBloc1, ImprimerCombiSaut = matrice.imprimerCombiSaut, PrendreBloc2 = matrice.comboPrendreBloc2, ImprimerBloc2 = matrice.imprimerBloc2, CoursesIn = matrice.Evenement_selection, LastBloc1 = matrice.lastBloc1, Saison = matrice.Saison, Activite = matrice.comboActivite, Entite = matrice.comboEntite, AbdDsq = matrice.comboAbdDsq, TpsDernier = matrice.comboTpsDuDernier, Presentation = matrice.comboPresentationCourses, ImprimerHeader = matrice.texteImprimerHeader, TypePoint = matrice.comboTypePoint, Criteres1 = matrice.criteres_bloc1, Criteres2 = matrice.criteres_bloc2, PtsMaxiBloc1 = matrice.MaxiPtsBloc1, DepartMini = nbdepartmini, ParticipationMini = matrice.numMinimumArrivee, CoefMaxiBlocs = txtcoefmaxi}
		});
	end
	-- report:SetZoom(10)
end

function CheckEstEcureuil(code_evenement)
	base:TableLoad(tEpreuve, 'Select * From Epreuve Where Code_evenement = '..code_evenement);
	for i = 0, tEpreuve:GetNbRows() -1 do
		if tEpreuve:GetCell('Code_niveau', i) ~= 'N_U16' then
			matrice.ecureuil = false;
			break;
		end
	end
end

function LitMatriceCourses(bolcalculer);	-- lecture des courses figurant dans la valeur Evenement_selection de la table Evenement_Matrice
	matrice.prendre_manche = false;
	if not matrice.Evenement_selection then
		return false;
	elseif matrice.Evenement_selection:len() == 0 then
		return false;
	end
	RempliTableauMatrice();
	cmd = 'Select * from Epreuve Where Code_evenement In('..matrice.Evenement_selection..') Order By Nombre_de_manche DESC';
	tEpreuve = base:TableLoad(cmd);
	local nb_manche_max = tEpreuve:GetCellInt('Nombre_de_manche', 0);
	local cmd = "Select Ev.Code, 0 Ordre, Repeat(' ',2) Flag_param, Repeat(' ',20) Pourcentage, Ev.Nom, Ev.Code_saison, Ep.Date_epreuve, Ep.Code_epreuve, Ep.Code_discipline, Repeat(' ',10) Discipline_alpine, 0 Participation, 0 Etape, 0 Facteur_f, Ep.Nombre_de_manche, Ev.Station, Ev.Codex Codex, Ev.Code_liste, 0 Bloc, 0 Obligatoire, 0 Prise, 0 Skip, 0 Coef_course, 0 Coef_manche, 0 Best_time, 0 Tps_maxi, 0 Diff_maxi, 0 Last_time, 0 Last_clt, 0 Nb_col, 0 Col_start";
	for i = 1, nb_manche_max do
		cmd = cmd.." ,0 Best_time_m"..i..", 0 Tps_maxi_m"..i..", 0 Diff_maxi_m"..i..", 0 Last_time_m"..i..", 0 Last_clt_m"..i;
	end
	cmd = cmd .." , Repeat(' ',50) Grille, Repeat(' ',3) Manche, Repeat(' ',60) Prendre, 0 Bloc1_maxi "..
	" From Evenement Ev, Epreuve Ep "..
	" Where Ev.Code = Ep.Code_evenement "..
	" And Ev.Code In("..matrice.Evenement_selection..") And Ep.Code_epreuve = 1 "..
	" Order By Ep.Date_epreuve, Codex";
	tMatrice_Courses = base:TableLoad(cmd);
	tMatrice_Courses:SetPrimary('Code');
	tMatrice_Courses:ChangeColumn('Bloc1_maxi', 'double');
	ReplaceTableEnvironnement(tMatrice_Courses, '_Matrice_Courses');
	matrice.typeBuild = matrice.typeBuild or 1;
	if bolcalculer == true then
		if matrice.numArretCalculApres and matrice.numArretCalculApres > 0 then 	-- supprimer les courses en trop
			for i = tMatrice_Courses:GetNbRows() -1 , 0, -1 do	
				if i >= matrice.numArretCalculApres then
					tMatrice_Courses:RemoveRowAt(i);			
				end											
			end		
		end
		for i = tMatrice_Courses:GetNbRows() -1 , 0, -1 do	
			local code = tMatrice_Courses:GetCellInt('Code', i);
			local racine = '['..code..']_';	-- Ex : [1549]_		recherche des paramétrages particuliers des courses
			if matrice[racine..'comboSkip'] then
				if i >= matrice.numArretCalculApres then
					tMatrice_Courses:RemoveRowAt(i);			
				end											
			end
		end		
	end
	matrice.bloc2 = false;
	matrice.combisaut = false;
	matrice.lastBloc1 = 0;
	matrice.nb_bloc1 = 0;
	matrice.nb_bloc2 = 0;
	matrice.nb_ajoutes = 0;
	matrice.course = {};
	matrice.disciplines = {};
	matrice.discipline = {};
	ajouter = {};
	for i = 0, tMatrice_Courses:GetNbRows() -1 do
		tMatrice_Courses:SetCell('Manche', i, 'Non');
		local idxcourse = i + 1;
		tMatrice_Courses:SetCell('Ordre', i, idxcourse);
		local bloc = 1;
		local flag_param = false;
		local pourcentage = '';
		local code = tMatrice_Courses:GetCellInt('Code', i);
		local nombre_de_manche = tMatrice_Courses:GetCellInt('Nombre_de_manche',i);
		local discipline = tMatrice_Courses:GetCell('Code_discipline',i);
		local discipline_alpine = discipline;
		local codex = tMatrice_Courses:GetCell('Codex', i);
		local tcodex = codex:Split('%.');
		tMatrice_Courses:SetCell('Codex', i, tcodex[1]);
		if tMatrice_Courses:GetCell('Code_discipline', i) == 'CS' then
			matrice.combisaut = true;
			if matrice.debug == true then
				adv.Alert('Select * From Epreuve_Alpine Where Code_evenement = '..tMatrice_Courses:GetCellInt('Code', i)..' And Code_epreuve = 1');
			end
			base:TableLoad(tEpreuve_Alpine, 'Select * From Epreuve_Alpine Where Code_evenement = '..tMatrice_Courses:GetCellInt('Code', i)..' And Code_epreuve = 1');
			discipline_alpine = tEpreuve_Alpine:GetCell('Info', 0);
			if discipline_alpine:len() == 0 then
				discipline_alpine = 'GS';
			end
		end
		tMatrice_Courses:SetCell('Discipline_alpine', i, discipline_alpine);
		if matrice.debug == true then
			adv.Alert('discipline alpine de la course '..idxcourse..' = '..discipline_alpine)
		end
		
		for j = 0, tDiscipline:GetNbRows() -1 do
			if tDiscipline:GetCell('Code', j) == discipline_alpine then
				if matrice.debug == true then
					adv.Alert("course n° "..(i+1)..", tDiscipline:GetCell('Code', j) = "..tDiscipline:GetCell('Code', j)..", discipline_alpine = "..discipline_alpine..", tDiscipline:GetCellInt('Facteur_f', j) = "..tDiscipline:GetCellInt('Facteur_f', j));
				end
				tMatrice_Courses:SetCell('Facteur_f', i, tDiscipline:GetCellInt('Facteur_f', j))
			end
		end		-- Facteur_f est celui de la course ou bien de la manche alpine du combi saut
		
		local racine = '['..code..']_';	-- Ex : [1549]_		recherche des paramétrages particuliers des courses
		if matrice[racine..'numBloc'] then
			bloc = 2;
			flag_param = true;
			matrice.bloc2 = true;
		end
		if bloc == 1 then matrice.lastBloc1 = idxcourse; end
		tMatrice_Courses:SetCell('Bloc', i, bloc);
		if matrice[racine..'coefCourse'] then
			tMatrice_Courses:SetCell('Coef_course', i, matrice[racine..'coefCourse']);
			flag_param = true;
		else
			tMatrice_Courses:SetCell('Coef_course', i, matrice['coefDefautCourseBloc'..bloc]);
		end
		if matrice[racine..'coefManche'] then
			tMatrice_Courses:SetCell('Coef_manche', i, matrice[racine..'coefManche']);
			flag_param = true;
		else
			tMatrice_Courses:SetCell('Coef_manche', i, matrice['coefDefautMancheBloc'..bloc]);
		end
		if nombre_de_manche > 1 then
			pourcentage = '('..tMatrice_Courses:GetCellInt('Coef_course', i)..'% / '..tMatrice_Courses:GetCellInt('Coef_manche', i)..'%)';
		else
			pourcentage = '('..tMatrice_Courses:GetCellInt('Coef_manche', i)..'%)';
		end
		tMatrice_Courses:SetCell('Pourcentage', i, pourcentage);
		if matrice[racine..'comboPrendre'] then
			tMatrice_Courses:SetCell('Prendre', i, matrice[racine..'comboPrendre']);
			flag_param = true;
		else
			tMatrice_Courses:SetCell('Prendre', i, matrice['comboPrendreBloc'..bloc]);
		end
		if matrice[racine..'comboObligatoire'] then
			tMatrice_Courses:SetCell('Obligatoire', i, -1);
			flag_param = true;
		end
		if matrice[racine..'comboSkip'] then
			tMatrice_Courses:SetCell('Skip', i, 1);
			flag_param = true;
		end
		if matrice[racine..'comboManche'] and nombre_de_manche == 1 then
			tMatrice_Courses:SetCell('Manche', i, 'Oui');
			tMatrice_Courses:SetCell('Coef_course', i, tMatrice_Courses:SetCell('Coef_manche', i));
			flag_param = true;
		end
		if matrice[racine..'etape'] then
			tMatrice_Courses:SetCell('Etape', i,  matrice[racine..'etape']);
			flag_param = true;
		end
		if matrice[racine..'comboGrille'] then
			tMatrice_Courses:SetCell('Grille', i, matrice[racine..'comboGrille']);
			flag_param = true;
		else
			tMatrice_Courses:SetCell('Grille', i, matrice.comboGrille);
		end
		if flag_param == true then 
			tMatrice_Courses:SetCell('Flag_param', i, '* ');
		end

		if not matrice.disciplines[discipline] then
			matrice.disciplines[discipline] = {};
			matrice.disciplines[discipline][1] = {};
			matrice.disciplines[discipline][2] = {}
			matrice.disciplines[discipline][1].nombre = 0;
			matrice.disciplines[discipline][2].nombre = 0;
			table.insert(matrice.discipline, {Code = discipline, Facteur_f = tMatrice_Courses:GetCellInt('Facteur_f', i)});
		end
		if not matrice.disciplines['*'] then 
			matrice.disciplines['*'] = {};
			matrice.disciplines['*'][1] = {};
			matrice.disciplines['*'][2] = {};
			matrice.disciplines['*'][1].nombre = 0;
			matrice.disciplines['*'][2].nombre = 0;
		end
		matrice.disciplines[discipline][bloc].nombre = matrice.disciplines[discipline][bloc].nombre + 1;
		matrice.disciplines['*'][bloc].nombre = matrice.disciplines['*'][bloc].nombre + 1;
	
		local placevaleur = {};
		if string.find(matrice.comboTypePoint, 'place') then   
			local grille = tMatrice_Courses:GetCell('Grille', i);
			local r = tGrille_Point_Place:GetIndexRow('Libelle', grille);
			if r and r >= 0 then
				local cmd = "Select * From Place_valeur Where Code_activite = '"..matrice.code_activite.."' And Code_grille = '"..tGrille_Point_Place:GetCell('Code', r).."' And Code_saison = '"..matrice.Saison.."' Order By Place";
				base:TableLoad(tPlace_Valeur, cmd);
				for i = 0, tPlace_Valeur:GetNbRows()-1 do
					table.insert(placevaleur, { Place = tPlace_Valeur:GetCellInt('Place', i), Point = tPlace_Valeur:GetCellDouble('Point', i) });
				end
			end
			if string.find(tMatrice_Courses:GetCell('Prendre', i), 'à') or string.find(tMatrice_Courses:GetCell('Prendre', i), 'Idem') then		
				-- tMatrice_Courses:SetCell('Coef_course', i, 100);
				-- tMatrice_Courses:SetCell('Coef_manche', i, 100);
			end
		else  
			tMatrice_Courses:SetCell('Coef_course', i, 100);
			tMatrice_Courses:SetCell('Coef_manche', i, 100);
		end
		if nombre_de_manche == 1 and tMatrice_Courses:GetCell('Manche', i) == 'Non' then
			tMatrice_Courses:SetCell('Coef_manche', i, tMatrice_Courses:GetCellInt('Coef_course', i));
		end
		ajouter[idxcourse] = {};
		local cle_ajouter = '%['..code..'%]_ajouter';
		for j = 0, tEvenement_Matrice:GetNbRows()-1 do
			local cle = tEvenement_Matrice:GetCell('Cle', i);
			if string.find(cle, cle_ajouter) then
				local pts =tonumber(tEvenement_Matrice:GetCell('Valeur', j)) or 0;
				local identite = '';
				local tData = cle:Split('|');
				local code_coureur = tData[2];
				matrice.nb_ajoutes = matrice.nb_ajoutes + 1;
				ajouter[idxcourse][code_coureur] = {};
				ajouter[idxcourse][code_coureur].Pts = pts;
			end
		end
		matrice.last_discipline = discipline;
		matrice.last_liste = tMatrice_Courses:GetCell('Code_liste', i);
		table.insert(matrice.course, 
			{Code = tMatrice_Courses:GetCell('Code', i), 
			Bloc = tMatrice_Courses:GetCellInt('Bloc', i), 
			Etape = tMatrice_Courses:GetCellInt('Etape', i), 
			Codex = tMatrice_Courses:GetCell('Codex', i), 
			Code_liste = tMatrice_Courses:GetCellInt('Code_liste', i), 
			Code_saison = tMatrice_Courses:GetCell('Code_saison', i), 
			Coef_course = tMatrice_Courses:GetCellInt('Coef_course', i), 
			Coef_manche = tMatrice_Courses:GetCellInt('Coef_manche', i), 
			Date_epreuve = tMatrice_Courses:GetCell('Date_epreuve', i), 
			Discipline = tMatrice_Courses:GetCell('Code_discipline', i),  
			Manche = tMatrice_Courses:GetCell('Manche', i),  
			Discipline_alpine = discipline_alpine, 
			Facteur_f = tMatrice_Courses:GetCellInt('Facteur_f', i), 
			Grille = placevaleur, 
			Nom = tMatrice_Courses:GetCell('Nom', i), 
			Nombre_de_manche = tMatrice_Courses:GetCellInt('Nombre_de_manche', i), 
			Obligatoire = tMatrice_Courses:GetCellInt('Obligatoire', i), 
			Ordre = idxcourse, 
			Prendre = tMatrice_Courses:GetCell('Prendre', i),
			Skip = tMatrice_Courses:GetCellInt('Skip', i),
			Station = tMatrice_Courses:GetCell('Station', i), 
			Best_time = tMatrice_Courses:GetCellInt('Best_time', i), 
			Diff_maxi = tMatrice_Courses:GetCellInt('Diff_maxi', i),
			Last_clt = tMatrice_Courses:GetCellInt('Last_clt', i), 
			Last_time = tMatrice_Courses:GetCellInt('Last_time', i), 
			Tps_maxi = tMatrice_Courses:GetCellInt('Tps_maxi', i), 
			Participation = 0,
			Runs = {}
			});
	end
	matrice.ecureuil = true;
	for i = 0,  tMatrice_Courses:GetNbRows() -1 do
		local code_evenement = tMatrice_Courses:GetCell('Code', i);
		CheckEstEcureuil(code_evenement);
		if matrice.numTypeCritere < 3 then 
			if discipline ~= 'CS' then
				if not string.find(matrice.comboPrendreBloc1, '1%.') then
					matrice.prendre_manche = true;
				end
				if matrice.bloc2 == true then
					if not string.find(matrice.comboPrendreBloc2, '1%.') then
						matrice.prendre_manche = true;
					end
				end
				local prendre = tMatrice_Courses:GetCell('Prendre', i);
				if not string.find(prendre, '1%.') then
					matrice.prendre_manche = true;
				end
				-- if matrice.prendre_manche == false then 
					-- tMatrice_Courses:SetCell('Nombre_de_manche', i, 0);
					-- matrice.course[(i+1)].Nombre_de_manche = 0;
				-- end
			end
		end
	end
	adv.Alert('matrice.ecureuil = '..tostring(matrice.ecureuil));
	SortTable('<', matrice.discipline, {'Facteur_f'});
	if matrice.debug == true then
		adv.Alert("LitMatriceCourses - Snapshot('Matrice_Courses.db3')");
		tMatrice_Courses:Snapshot('Matrice_Courses.db3');
	end
end

function RempliTableauMatrice()		-- lescture de toutes les variables de la table Evenement_Matrice et affectation éventuelle des variables dans les contrôles de la boîte de dialogue
	local cmd = 'Select * From Evenement_Matrice Where Code_evenement = '..matrice.code_evenement..' Order By Cle';
	base:TableLoad(tEvenement_Matrice, cmd);
	for i = 0, tEvenement_Matrice:GetNbRows() -1 do
		local control = tEvenement_Matrice:GetCell("Cle", i); -- donne le nom du contrôle
		local valeur = nil;		
		-- les variables contenant 'num ou 'coef' sont des variables numériques
		if (string.find(control, 'num')) or (string.find(control, 'coef')) then
			valeur = GetValueNumber(control, 0);  	-- retourne 0 si on ne trouve pas de valeur
			matrice[control] = valeur;
		else
			valeur = GetValue(control, '');			-- retourne '' si on ne trouve pas de valeur
			matrice[control] = valeur;
		end
		if string.find(control, 'critere') then
			matrice.numTypeCritere = tonumber(control:sub(1,1)) or 0;
		end
	end
	if matrice.code_grille:len() > 0 then
		local r = tGrille_Point_Place:GetIndexRow('Code', matrice.code_grille);
		if r >= 0 then
			matrice.comboGrille = tGrille_Point_Place:GetCell('Libelle', r);
		end
	end

	dlgConfig:Refresh();
end

function CreateTablesCombo()

	tOuiNon = sqlTable.Create('_OuiNon');
	tOuiNon:AddColumn({ name = 'Choix', label = 'Choix', type = sqlType.TEXT , width = 3, style = sqlType.NULL});
	local row = tOuiNon:AddRow()
	tOuiNon:SetCell('Choix', row , 'Oui');
	local row = tOuiNon:AddRow()
	tOuiNon:SetCell('Choix', row , 'Non');
	ReplaceTableEnvironnement(tOuiNon, '_OuiNon');
	
	tColResultatPar = {};
	tResultatPar = sqlTable.Create('_ResultatPar');
	tResultatPar:AddColumn({ name = 'Choix', label = 'Choix', type = sqlType.TEXT , width =10, style = sqlType.NULL});
	local row = tResultatPar:AddRow()
	tResultatPar:SetCell('Choix', row , 'Sans objet');
	local row = tResultatPar:AddRow()
	tResultatPar:SetCell('Choix', row , 'Catégorie');
	table.insert(tColResultatPar, 'Categ');
	local row = tResultatPar:AddRow()
	tResultatPar:SetCell('Choix', row , 'Groupe');
	table.insert(tColResultatPar, 'Groupe');
	local row = tResultatPar:AddRow()
	tResultatPar:SetCell('Choix', row , 'Equipe');
	table.insert(tColResultatPar, 'Equipe');
	local row = tResultatPar:AddRow()
	tResultatPar:SetCell('Choix', row , 'Critère');
	table.insert(tColResultatPar, 'Critère');
	ReplaceTableEnvironnement(tResultatPar, '_ResultatPar');
	
end

function CreateTableListe()
	local cmd = 'Select ';
	if matrice.comboActivite == 'ALP' then
		if matrice.comboEntite == 'FFS' then
			cmd  = cmd..' * From Liste Where Seasoncode = '..matrice.Saison.." And Type_classement = 'FAU' Order By Validfrom";
		else
			cmd  = cmd..' * From Liste Where Seasoncode = '..matrice.Saison.." And Type_classement = 'IAU' Order By Validfrom";
		end
	else
	end
	base:TableLoad(tListe, cmd);
end

function CreateTypeClassement()
	if matrice.comboActivite == "ALP" then
		if matrice.comboEntite == 'FIS' then
			cmd = "Select Code, Libelle, Ordre From Type_classement Where Code IN('IASL', 'IAGS', 'IASG', 'IASC') Order By Ordre";
 		else
			cmd = "Select Code, Libelle, Ordre From Type_classement Where Code IN('FAU') Order By Ordre";
		end
		base:TableLoad(tType_Classement, cmd);
		if matrice.comboEntite == 'FIS' then
			local row = tType_Classement:AddRow();
			tType_Classement:SetCell('Code', row, 'Technique');
			tType_Classement:SetCell('Libelle', row, 'Meilleurs Pts en SL / GS');
			tType_Classement:SetCell('Ordre', row, 100);
			local row = tType_Classement:AddRow();
			tType_Classement:SetCell('Code', row, 'Vitesse');
			tType_Classement:SetCell('Libelle', row, 'Meilleurs Pts en SG / DH');
			tType_Classement:SetCell('Ordre', row, 200);
		end
	else
	end
	if matrice.debug == true then
		adv.Alert("tType_Classement:Snapshot('Type_Classement.db3')");
		tType_Classement:Snapshot('Type_Classement.db3');
	end
end

function LitMatrice(dialogue)	-- lecture des variables et affectation des valeurs dans les contrôles
	matrice.configFiltre = 1;
	matrice.numTypeCritere = 0;
	-- on charge toutes les lignes de la table Evenement_Matrice pour le matrice.code_evenement donné
	-- le tableau associatif matrice est vérifié et complété si besoin.
	RempliTableauMatrice();
	-- matrice.analyseGaucheClassement = matrice.analyseGaucheClassement or 'Listes';
	matrice.analyseGaucheListe = matrice.analyseGaucheListe or '';
	matrice.analyseGaucheDiscipline = matrice.analyseGaucheDiscipline or '';
	matrice.coefDefautCourseBloc1 = matrice.coefDefautCourseBloc1 or GetValueNumber("coefDefautCourseBloc1", 100);
	matrice.coefDefautCourseBloc2 = matrice.coefDefautCourseBloc2 or GetValueNumber("coefDefautCourseBloc2", 100);
	matrice.coefDefautMancheBloc1 = matrice.coefDefautMancheBloc1 or GetValueNumber("coefDefautMancheBloc1", 100);
	matrice.coefDefautMancheBloc2 = matrice.coefDefautMancheBloc2 or GetValueNumber("coefDefautMancheBloc2", 100);
	matrice.coefPourcentageMaxiBloc1 = matrice.coefPourcentageMaxiBloc1 or GetValueNumber("coefPourcentageMaxiBloc1", 0);
	matrice.coefPourcentageMaxiBloc2 = matrice.coefPourcentageMaxiBloc2 or GetValueNumber("coefPourcentageMaxiBloc2", 0);
	matrice.coefReduction = matrice.coefReduction or GetValueNumber("coefReduction", 0);
	matrice.comboAbdDsq = matrice.comboAbdDsq or GetValue("comboAbdDsq", "Non");
	matrice.comboActivite = matrice.comboActivite or GetValue("comboActivite", "ALP");
	matrice.comboEntite = matrice.comboEntite or GetValue("comboEntite", "FFS");
	matrice.comboGarderInfQuota = matrice.comboGarderInfQuota or GetValue("comboGarderInfQuota", "Non");
	matrice.combListe0Entite = matrice.combListe0Entite or GetValue('combListe0Entite', matrice.comboEntite);
	matrice.comboListe0Classement = matrice.comboListe0Classement or GetValue('comboListe0Classement', '');
	matrice.comboListe0 = matrice.comboListe0 or GetValue('comboListe0', '');
	matrice.comboRecalculFiltrePoints = matrice.comboRecalculFiltrePoints or GetValue('comboRecalculFiltrePoints', 'Non');
	matrice.numPtsBas = matrice.numPtsBas or GetValueNumber('numPtsBas', 0)
	matrice.numPtsHaut = matrice.numPtsHaut or GetValueNumber('numPtsHaut', 0)
	matrice.comboListe1 = matrice.comboListe1 or GetValue('comboListe1', nil);
	matrice.comboListe2 = matrice.comboListe2 or GetValue('comboListe2', nil);
	matrice.comboListe1Classement = matrice.comboListe1Classement or GetValue('comboListe1Classement', nil);
	matrice.comboListe2Classement = matrice.comboListe2Classement or GetValue('comboListe2Classement', nil);
	matrice.comboListePrimaute = matrice.comboListePrimaute or GetValue('comboListePrimaute', 'au classement');
	matrice.comboOrientation = matrice.comboOrientation or GetValue("comboOrientation", 'Portrait');
	matrice.comboPrendreBloc1 = matrice.comboPrendreBloc1 or GetValue("comboPrendreBloc1", "Classement général");
	matrice.comboPrendreBloc2 = matrice.comboPrendreBloc2 or GetValue("comboPrendreBloc2", "Classement général");
	matrice.comboPresentationCourses = matrice.comboPresentationCourses or GetValue("comboPresentationCourses", "Présentation horizontale type Ski Chrono Tour (par défaut)");
	matrice.comboSexe = matrice.comboSexe or GetValue("comboSexe", 'M');
	matrice.comboResultatPar = matrice.comboResultatPar or GetValue("comboResultatPar", 'Sans objet');
	local chaine = "$(Sexe):In('"..matrice.comboSexe.."')";
	matrice.Cle_filtrage = matrice.Cle_filtrage or GetValue("Cle_filtrage", chaine);
	
	-- local chaine_er = "and %$%(Groupe%):In%('TOUS'%)";
	-- local chaine_categ = "and %$%(Categ%):In%('TOUS'%)";
	if matrice.Evenement_selection:len() == 0 then
		matrice.Evenement_selection = '-999999';
	end
	matrice.Evenement_selection = matrice.Evenement_selection or -1;
	local cmd = "Select Distinct Categ From Resultat Where Code_evenement in ("..matrice.Evenement_selection..") And Sexe = '"..matrice.comboSexe.."'";
	tCategPresentes = base:TableLoad(cmd);
	tCategPresentes:SetCounter('Categ');
	ReplaceTableEnvironnement(tCategPresentes, '_tCategPresentes');
	local selectionresultatpar = 0;
	if matrice.comboResultatPar ~= 'Sans objet' then
		if matrice.comboResultatPar == 'Catégorie' then
			selectionresultatpar = 1;
		elseif matrice.comboResultatPar == 'Groupe' then
			selectionresultatpar = 2;
		elseif matrice.comboResultatPar == 'Equipe' then
			selectionresultatpar = 3;
		elseif matrice.comboResultatPar == 'Critère' then
			selectionresultatpar = 4;
		end
	end
	if selectionresultatpar > 0 then
		matrice.tGroupesCalcul = {};
		matrice.tResultatsGroupes = {};
		matrice.col_resultat_par = tColResultatPar[selectionresultatpar];
		local parcol = tColResultatPar[selectionresultatpar];
		cmd = "Select Code_coureur, "..parcol.." From Resultat Where Code_evenement in ("..matrice.Evenement_selection..") And Sexe = '"..matrice.comboSexe.."' Group By Code_coureur, "..parcol;
		local tGroupes = base:TableLoad(cmd)
		tGroupes:SetCounter(parcol);
		for i = 0, tGroupes:GetCounter(parcol):GetNbRows() -1 do 
			table.insert(matrice.tGroupesCalcul, {ColGroupe = parcol, Groupe = tGroupes:GetCounter(parcol):GetCell(0,i), Nombre = tGroupes:GetCounter(parcol):GetCellInt(1,i), Filtre = matrice.Cle_filtrage.." and $("..parcol.."):In('"..tGroupes:GetCounter(parcol):GetCell(0,i).."')"});
			local filtre = matrice.Cle_filtrage.." and $("..parcol.."):In('"..tGroupes:GetCounter(parcol):GetCell(0,i).."')"
			table.insert(matrice.tResultatsGroupes, 
				{ColRegroupement = parcol, 
				Nombre = tGroupes:GetCounter(parcol):GetCellInt(1,i), 
				Filtre = filtre
				}
			);
		end
		-- for i = 1, #matrice.tResultatsGroupes do
			-- adv.Alert('matrice.tResultatsGroupes[i].ColRegroupement = '..matrice.tResultatsGroupes[i].ColRegroupement..', matrice.tResultatsGroupes[i].Nombre = '..matrice.tResultatsGroupes[i].Nombre..', matrice.tResultatsGroupes[i].Filtre = '..matrice.tResultatsGroupes[i].Filtre);
		-- end
	end

	matrice.comboTpsDuDernier = matrice.comboTpsDuDernier or GetValue("comboTpsDuDernier", "Non");
	matrice.comboTriSortie = matrice.comboTriSortie or GetValue("comboTriSortie", "Classement");
	matrice.comboTypePoint = matrice.comboTypePoint or GetValue("comboTypePoint", "Points place");
	matrice.imprimerBloc1 = matrice.imprimerBloc1 or 'Clt,0,Clt|Tps,0,Tps|Diff,0,Diff|Pts,1,Pts|Cltrun,0,Clt|Tpsrun,0,Tps|Diffrun,0,Diff|Ptsrun,0,M.|Ptstotal,0,Total|EtapeClt,0,Clt|EtapePts,0,Pts';
	matrice.imprimerBloc2 = matrice.imprimerBloc2 or 'Clt,0|Tps,0|Diff,0|Pts,1|Cltrun,0|Tpsrun,0|Diffrun,0|Ptsrun,0|Ptstotal,0';
	matrice.imprimerCombiSaut = matrice.imprimerCombiSaut or 'Cltcs,1|Lng_saut,1|Clt_saut,1|Pts_saut,1|Tps_alpin,1|Clt_alpin,1|Pts_alpin,1|Ptstotalcs,1';
	matrice.imprimerColonnes = matrice.imprimerColonnes or 'Code_coureur,Code,center,1|Identite,Identité,left,1|Sexe,S.,center,1|An,An,center,1|Categ,Cat.,center,0|Nation,Nat.,center,0|Comite,CR,center,0|Club,Club,left,0|Groupe,Groupe,left,0|Equipe,Equipe,left,0|Critere,Critère,left,0|Liste1,Liste,center,0|Liste2,Liste,center,0|Delta,Delta,center,0';
	matrice.numArretCalculApres = matrice.numArretCalculApres or GetValueNumber("numArretCalculApres", 0);
	matrice.numDepartMini = matrice.numDepartMini or GetValueNumber("numDepartMini", 0);
	matrice.numMalusAbdDsq = matrice.numMalusAbdDsq or GetValueNumber("numMalusAbdDsq", 0);
	matrice.numMalusAbs = matrice.numMalusAbs or GetValueNumber("numMalusAbs", 0);
	matrice.numMinimumArrivee = matrice.numMinimumArrivee or GetValueNumber("numMinimumArrivee", 0);
	matrice.numPenalisationSaut = matrice.numPenalisationSaut or GetValueNumber("numPenalisationSaut", 0);
	matrice.numPtsMaxi = matrice.numPtsMaxi or GetValueNumber("numPtsMaxi", 9999);
	matrice.numPtsMini = matrice.numPtsMini or GetValueNumber("numPtsMini", 0);
	matrice.numPtsPresence = matrice.numPtsPresence or GetValueNumber("numPtsPresence", 0);
	matrice.numEtapeMini = matrice.numEtapeMini or GetValueNumber("numEtapeMini", 0);
	matrice.selectionRegroupement =  matrice.selectionRegroupement or GetValue("selectionRegroupement", '');
	matrice.texteCodeComplet = matrice.texteCodeComplet or GetValue ("texteCodeComplet", 'Non')
	matrice.texteFontSize = matrice.texteFontSize or 8;
	matrice.texteImprimerClubLong = matrice.texteImprimerClubLong or 'Oui';
	matrice.texteFiltreSupplementaire = matrice.texteFiltreSupplementaire or GetValue("texteFiltreSupplementaire", 'Non');
	matrice.texteImprimerStatCourses = matrice.texteImprimerStatCourses or GetValue("texteImprimerStatCourses", "Non");
	matrice.texteImprimerDeparts = matrice.texteImprimerDeparts or GetValue ("texteImprimerDeparts", 'Oui');
	matrice.texteImprimerEtapes = matrice.texteImprimerDeparts or GetValue ("texteImprimerEtapes", 'Non');
	matrice.texteImprimerPourcentage = matrice.texteImprimerPourcentage or GetValue ("texteImprimerPourcentage", 'Non');
	matrice.texteImprimerHeader = matrice.texteImprimerHeader or GetValue ("texteImprimerHeader", 'Oui');
	matrice.texteImprimerLayer = matrice.texteImprimerLayer or '';
	matrice.texteImprimerLayerPage = matrice.texteImprimerLayerPage or 'Toutes les pages';
	matrice.texteLargeurEtroite = matrice.texteLargeurEtroite or GetValue ("texteLargeurEtroite", '1');
	matrice.texteLargeurLarge = matrice.texteLargeurLarge or GetValue ("texteLargeurLarge", '1.5');
	matrice.texteLigne2Texte = matrice.texteLigne2Texte or GetValue ("texteLigne2Texte", 'Nombre de résultats :')
	matrice.texteMargeHaute1 = matrice.texteMargeHaute1 or 1;
	matrice.texteMargeHaute2 = matrice.texteMargeHaute2 or 1;
	matrice.texteNbColPresCourses = matrice.texteNbColPresCourses or GetValue ("texteNbColPresCourses", '3');
	matrice.texteImageStatCourses = matrice.texteImageStatCourses or GetValue ("texteImageStatCourses", '');
	matrice.texteComiteOrigine = matrice.texteComiteOrigine or GetValue("texteComiteOrigine", 'Non');
	matrice.texteCodex = matrice.texteCodex or GetValue("texteCodex", 'Non');
	BuildRegroupement();

	matrice.scriptLUA = matrice.scriptLUA or GetValue("scriptLUA", "")
	matrice.Evenement_support = matrice.Evenement_support or GetValue("Evenement_support", '0,0');
	local coursesupport = matrice.Evenement_support:Split(',');
	matrice.support_inclusion = tonumber(coursesupport[1]) or 0;
	matrice.support_exclusion = tonumber(coursesupport[2] or 0);
	matrice.support_flaguer = matrice.support_flaguer or GetValueNumber("Evenement_support_flaguer", 0);
	
	-- on fixe les points par défaut si on est en points place ou en points course
	if string.find(matrice.comboTypePoint, 'place') then -- points place
		BuildGrilles_Point_Place();
		matrice.defaut_point = 0;
		matrice.lastcompare = '>';
	else
		matrice.defaut_point = 100000;
		matrice.lastcompare = '<';
	end
	if matrice.debug == true then
		adv.Alert("LitMatrice - Snapshot('Grille_Point_Place.db3')");
		tGrille_Point_Place:Snapshot('Grille_Point_Place.db3');
	end
	local r = tGrille_Point_Place:GetIndexRow('Libelle', matrice.comboGrille);
	if r and r >= 0 then
		local cmd = "Select * From Place_Valeur Where Code_activite = '"..matrice.code_activite.."' And Code_grille = '"..tGrille_Point_Place:GetCell('Code', r).."' And Code_saison = '"..matrice.Saison.."' Order By Place";
		base:TableLoad(tPlace_Valeur, cmd);
		local placevaleur = {};
		for i = 0, tPlace_Valeur:GetNbRows()-1 do
			table.insert(placevaleur, { Place = tPlace_Valeur:GetCellInt('Place', i), Point = tPlace_Valeur:GetCellDouble('Point', i) });
		end
		matrice.grille = placevaleur;
	end

	CreateTableListe();
	CreateTypeClassement();
	ChargeDisciplines();  	-- on charge toutes les disciplines de la matrice


end

function GetCritere()	-- lecture de toutes les variables des critères de calculs s'ils existent
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		dlgConfig:MessageBox(
			"Vous devez ajouter au moins une course pour définir un critère.",
			"Merci de saisir une course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;
		return
	end
	if matrice.numTypeCritere == 1 then
		matrice.criteres_bloc1 = 'Prendre ';
		matrice.criteres_bloc2 = 'Prendre ';
	else
		matrice.criteres_bloc1 = 'Bloc 1 - Prendre ';
		matrice.criteres_bloc2 = 'Bloc 2 - Prendre ';
	end
	matrice.table_critere = {};
	matrice.numTypeCritere = 0;
	for i = 0, tEvenement_Matrice:GetNbRows()-1 do
		local cle = tEvenement_Matrice:GetCell('Cle', i);
		if string.find(cle, 'critere') then
			matrice.numTypeCritere = tonumber(string.sub(cle,1,1)) or 0;
			local val = tEvenement_Matrice:GetCell('Valeur', i);
			SplitCritere(val, i+1)
		end
	end
	-- matrice.table_critere remli dans split critère matrice.table_critere, {Critere = critere, TypeCritere = numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
	-- matrice.table_critere, {Critere = critere, TypeCritere = numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
	local virgule_bloc = {}; 
	local nb_critere = {};
	for i = 1, #matrice.table_critere do
		local bloc = matrice.table_critere[i].Bloc;
		local discipline = matrice.table_critere[i].Discipline;
		virgule_bloc[bloc] = virgule_bloc[bloc] or '';
		nb_critere[bloc] = nb_critere[bloc] or 0;
		nb_critere[bloc] = nb_critere[bloc] + 1;
		if nb_critere[bloc] > 1 then virgule_bloc[bloc] = ', '; end
		matrice.table_critere[i].NbCombien = tonumber(matrice.table_critere[i].NbCombien) or 0;
		matrice.table_critere[i].Sur = tonumber(matrice.table_critere[i].Sur) or 1;
		-- matrice.disciplines[discipline][bloc].nombre;
		-- matrice.disciplines['*'][bloc].nombre;
		if discipline ~= '*' then
			if matrice.table_critere[i].NbCombien >= matrice.table_critere[i].Sur then
				matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..' '..matrice.table_critere[i].Discipline;
			else
				local sur = matrice.table_critere[i].Sur;
				matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..' '..matrice.table_critere[i].Discipline.. ' sur '..sur;
			end
		else
			local sur = matrice.disciplines['*'][bloc].nombre;
			local quoi = ' courses';
			if matrice.table_critere[i].NbCombien == 1 then
				quoi = ' course';
			end
			matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..quoi..' sur '..sur..virgule_bloc[bloc];
		end
	end
	for i = 0, tMatrice_Courses:GetNbRows() -1 do
		if tMatrice_Courses:GetCellInt('Obligatoire', i) == -1 then
			local bloc = tMatrice_Courses:GetCellInt('Bloc', i);
			matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..' - course '..tMatrice_Courses:GetCellInt('Ordre', i)..' obligatoire. ';
		end
	end
end

function GetCritere2()	-- lecture de toutes les variables des critères de calculs s'ils existent
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		dlgConfig:MessageBox(
			"Vous devez ajouter au moins une course pour définir un critère.",
			"Merci de saisir une course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;
		return
	end
	if matrice.numTypeCritere == 1 then
		matrice.criteres_bloc1 = 'Prendre ';
		matrice.criteres_bloc2 = 'Prendre ';
	else
		matrice.criteres_bloc1 = 'Bloc 1 - Prendre ';
		matrice.criteres_bloc2 = 'Bloc 2 - Prendre ';
	end
	matrice.table_critere = {};
	matrice.numTypeCritere = 0;
	for i = 0, tEvenement_Matrice:GetNbRows()-1 do
		local cle = tEvenement_Matrice:GetCell('Cle', i);
		if string.find(cle, 'critere') then
			local type_critere = tonumber(string.sub(cle,1,1)) or 0;
			if type_critere > matrice.numTypeCritere then
				matrice.numTypeCritere = type_critere;
			end
			local val = tEvenement_Matrice:GetCell('Valeur', i);


			SplitCritere(val, i+1)
			table.insert(matrice.table_critere, {Critere = criterex, TypeCritere = matrice.numTypeCritere, Item = itemx, Bloc = blocx, Discipline = disciplinex, Prendre = prendre, Combien = combienx, NbCombien = nbcombienx, Sur = surx});
		end
	end
	do return end
	-- matrice.table_critere remli dans split critère matrice.table_critere, {Critere = critere, TypeCritere = numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
	local virgule_bloc = {}; 
	local nb_critere = {};
	for i = 1, #matrice.table_critere do
		local bloc = matrice.table_critere[i].Bloc;
		local discipline = matrice.table_critere[i].Discipline;
		virgule_bloc[bloc] = virgule_bloc[bloc] or '';
		nb_critere[bloc] = nb_critere[bloc] or 0;
		nb_critere[bloc] = nb_critere[bloc] + 1;
		if nb_critere[bloc] > 1 then virgule_bloc[bloc] = ', '; end
		matrice.table_critere[i].NbCombien = tonumber(matrice.table_critere[i].NbCombien) or 0;
		matrice.table_critere[i].Sur = tonumber(matrice.table_critere[i].Sur) or 1;
		-- matrice.disciplines[discipline][bloc].nombre;
		-- matrice.disciplines['*'][bloc].nombre;
		if discipline ~= '*' then
			if matrice.table_critere[i].NbCombien >= matrice.table_critere[i].Sur then
				matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..' '..matrice.table_critere[i].Discipline;
			else
				local sur = matrice.table_critere[i].Sur;
				matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..' '..matrice.table_critere[i].Discipline.. ' sur '..sur;
			end
		else
			local sur = matrice.disciplines['*'][bloc].nombre;
			local quoi = ' courses';
			if matrice.table_critere[i].NbCombien == 1 then
				quoi = ' course';
			end
			matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..virgule_bloc[bloc]..matrice.table_critere[i].Prendre..' '..matrice.table_critere[i].NbCombien..quoi..' sur '..sur..virgule_bloc[bloc];
		end
	end
	for i = 0, tMatrice_Courses:GetNbRows() -1 do
		if tMatrice_Courses:GetCellInt('Obligatoire', i) == -1 then
			local bloc = tMatrice_Courses:GetCellInt('Bloc', i);
			matrice['criteres_bloc'..bloc] = matrice['criteres_bloc'..bloc]..' - course '..tMatrice_Courses:GetCellInt('Ordre', i)..' obligatoire. ';
		end
	end
end

function TransformeCombien(discipline, bloc, combien, debugcombien)
	local arcombien = {};
	local numerateur = 1;
	local denominateur = 1;
	local retour = 0;
	discipline = discipline or '';
	local arDiscipline = discipline:Split(',');
	local nb_disciplines = 0;

	if arDiscipline[1] == '*' then
		for idx = 1, #matrice.course do
			if matrice.course[idx].Bloc == bloc then
				if string.find(matrice.course[idx].Prendre, '2') then
					nb_disciplines = nb_disciplines + matrice.course[idx].Nombre_de_manche;
				elseif string.find(matrice.course[idx].Prendre, '3') then	
					nb_disciplines = nb_disciplines + matrice.course[idx].Nombre_de_manche + 1;
				else
					nb_disciplines = nb_disciplines + 1;
				end
			end
		end
	else
		for i = 1, #arDiscipline do
			if string.find(matrice.comboPrendreBloc1, '1%.') then
				if arDiscipline[i] == 'SL' or arDiscipline[i] == 'GS' then
					local nombre = matrice.disciplines[arDiscipline[i]][1].nombre;
					nb_disciplines = nb_disciplines + nombre;
				else
					if matrice.disciplines[discipline] and matrice.disciplines[discipline][1] then
						nb_disciplines = nb_disciplines + matrice.disciplines[discipline][1].nombre;
					end	
				end
			elseif string.find(matrice.comboPrendreBloc1, '2%.') then
				if arDiscipline[i] == 'SL' or arDiscipline[i] == 'GS' then
					local nombre = matrice.disciplines[arDiscipline[i]][1].nombre * 2;
					nb_disciplines = nb_disciplines + nombre;
				else
					if matrice.disciplines[discipline] and matrice.disciplines[discipline][1] then
						nb_disciplines = nb_disciplines + matrice.disciplines[discipline][1].nombre;
					end	
				end
				if debugcombien then
					adv.Alert(' on passe dans TransformeCombien (2) avec TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(debugcombien)..'), nb_disciplines = '..nb_disciplines..'\n');
				end
				if debugcombien then
					adv.Alert(' on passe dans TransformeCombien (2) avec TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(debugcombien)..'), nb_disciplines = '..nb_disciplines..'\n');
				end
			elseif string.find(matrice.comboPrendreBloc1, '3%.') then	
				if arDiscipline[i] == 'SL' or arDiscipline[i] == 'GS' then
					local nombre = matrice.disciplines[arDiscipline[i]][1].nombre * 3;
					nb_disciplines = nb_disciplines + nombre;
				else
					if matrice.disciplines[discipline] and matrice.disciplines[discipline][1] then
						nb_disciplines = nb_disciplines + matrice.disciplines[discipline][1].nombre;
					end	
				end
				if debugcombien then
					adv.Alert(' on passe dans TransformeCombien avec TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(debugcombien)..'), nb_disciplines = '..nb_disciplines..'\n');
				end
			elseif string.find(matrice.comboPrendreBloc1, '2%.') then
				if arDiscipline[i] == 'SL' or arDiscipline[i] == 'GS' then
					local nombre = matrice.disciplines[arDiscipline[i]][1].nombre * 2;
					nb_disciplines = nb_disciplines + nombre;
				else
					if matrice.disciplines[discipline] and matrice.disciplines[discipline][1] then
						nb_disciplines = nb_disciplines + matrice.disciplines[discipline][1].nombre;
					end	
				end
				if debugcombien then
					adv.Alert(' on passe dans TransformeCombien (2) avec TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(debugcombien)..'), nb_disciplines = '..nb_disciplines..'\n');
				end
				if debugcombien then
					adv.Alert(' on passe dans TransformeCombien (2) avec TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(debugcombien)..'), nb_disciplines = '..nb_disciplines..'\n');
				end
			else
				if matrice.disciplines[discipline] and matrice.disciplines[discipline][1] then
					nb_disciplines = nb_disciplines + matrice.disciplines[discipline][1].nombre;
				end	
			end
		end
	end
	combien = combien or '';
	if string.find(combien, 'sur') then				-- on a 5 sur 9
		local arcombien = combien:Split('sur');
		retour = arcombien[1];
		nb_disciplines = arcombien[2];
	end
	if string.find(combien,'/') then	-- on a une fraction ex : 2/3
		arcombien = combien:Split('/');
		numerateur = tonumber(arcombien[1]) or 0;
		denominateur = tonumber(arcombien[2]) or 1;
		retour = math.floor(nb_disciplines * numerateur / denominateur);
	elseif string.find(combien, '%%') then				-- on a un pourcentage 75% -> 75/100
		retour = string.gsub(combien, "%D", "");
		retour = tonumber(retour) or 0;
		retour = math.floor(nb_disciplines * retour / 100);
	else
		retour = tonumber(combien) or 0;
	end

	if retour < 1 then retour = 1; end
	return retour, nb_disciplines;
end

function SplitCritere(critere, idxcritere)
	-- Course|1|SG|au maximum|1/2
	local numtypecritere = 0;
	local arcritere = critere:Split('|');
	local item = arcritere[1];
	local bloc = tonumber(arcritere[2]) or 1;
	local discipline = arcritere[3];
	local prendre = arcritere[4];
	local combien = arcritere[5];
	
	local arDiscipline = discipline:Split(',');
	local nb_disciplines = 0;
	local ok = false;
	for i = 1, #arDiscipline do
		local discipline = arDiscipline[i];
		if not matrice.disciplines[discipline] then
			app.GetAuiFrame():MessageBox(
					"Attention : le critère n° "..idxcritere.." est incompatible\navec les courses à prendre en compte !!!\nUne ou plusieurs diciplines contenues dans\ncelui-ci n'existent pas dans les courses.",
					"Erreur sur le critère n° "..idxcritere, 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					) 
			break;
		end
		if matrice.disciplines[discipline] and matrice.disciplines[discipline][bloc] then
			ok = true;
			nb_disciplines = nb_disciplines + matrice.disciplines[discipline][bloc].nombre;
		else
			matrice.disciplines[discipline] = {};
			matrice.disciplines[discipline][bloc] = {};
			matrice.disciplines[discipline][bloc].nombre = 0;
		end
	end

	if matrice.debug == true then
		debugcombien = true;
		adv.Alert('\nfunction SplitCritere('..critere..', '..idxcritere..')');
		adv.Alert('on va faire : TransformeCombien('..discipline..', '..bloc..', '..combien..', '..tostring(matrice.debug));
	end
	nbcombien, sur = TransformeCombien(discipline, bloc, combien, matrice.debug);
	if ok == true then
		if matrice.debug == true then
			adv.Alert('\n     On insère le critère dans la table matrice.table_critere');
			adv.Alert('		Critere = '..critere..', TypeCritere = '..matrice.numTypeCritere..', Item = '..item..', Bloc = '..bloc..', Discipline = '..discipline..', Combien = '..tostring(combien)..', NbCombien = '..nbcombien..', Sur = '..tostring(sur))
		end
		table.insert(matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur});
	end
end

function OnSavedlgCritere1();	-- lecture et écriture des variables pour un critère de type 1
	-- Course|1|SG|au maximum|1/2
	if matrice.comboTypePoint == 'course' then
		dlgCritere1:MessageBox(
			"Vous devez définir un filtre pour chaque discipline.",
			"Paramétrage du critère", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;	
	end
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle Like 'numTypeCritere%' or Cle Like '%critere%')";
	base:Query(cmd);
	matrice.numTypeCritere = 1;
	matrice.table_critere = {};
	local item = 'Course';
	local bloc = 1;
	for i = 0, 14 do
		local prendre = dlgCritere1:GetWindowName('prendre'..i):GetValue();
		local discipline = dlgCritere1:GetWindowName('disciplineschoisies'..i):GetValue();
		local combien = dlgCritere1:GetWindowName('combien'..i):GetValue();
		if combien:len() > 3 then
			if not string.find(combien, '%%') and not string.find(combien, '/') and not string.find(combien, 'sur') then
				dlgCritere1:MessageBox(
					"Vous avez mal configuré le critère à la ligne "..(i+1).." !!!",
					"Paramétrage du critère", 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					) ;	
			end
		end
		combien = string.gsub(combien, "%s+", "")
		local chaine = item..'|'..bloc..'|'..discipline..'|'..prendre..'|'..combien;
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- verifier que les disciplines définies dans le critère existent bien si on arrête les calculs après une certaine course
			AddRowEvenement_Matrice('1critere'..(i+1), chaine);
		end
	end
	RempliTableauMatrice();
	LitMatriceCourses(false);
	GetCritere();
	dlgCritere1:EndModal(idButton.CANCEL)
end

function AffichedlgCritere1()	-- boîte de dialogue pour un critère de type 1
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		dlgConfig:MessageBox(
			"Vous devez rajouter au moins une course\navant de définir un critère de calcul",
			"Merci de saisir une course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;
		return
	end
	if matrice.comboTypePoint:find('course') then
		dlgConfig:MessageBox(
			"ATTENTION, vous devez définir un filtre pour chaque discipline.",
			"Paramétrage du critère", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;	
	end
	dlgCritere1 = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Critères simples de calcul par disciplines', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgCritere1:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'criteretype1', 		-- Facultatif si le node_name est unique ...
		imageclear = app.GetPath()..'/res/32x32_clear.png'
	});

	-- Toolbar 
	local tbcriteretype1 = dlgCritere1:GetWindowName('tbcriteretype1');
	tbcriteretype1:AddStretchableSpace();
	local btnValider = tbcriteretype1:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbcriteretype1:AddSeparator();
	local btnRAZ = tbcriteretype1:AddTool("RAZ critère", "./res/32x32_clear.png");
	tbcriteretype1:AddSeparator();
	local btnRetour = tbcriteretype1:AddTool("Retour", "./res/32x32_exit.png");
	tbcriteretype1:AddStretchableSpace();
	tbcriteretype1:Realize();
	
	GetCritere();
	--{Item = Course ou Manche, Bloc = 0 ou 1 ou 2, Discipline, Prendre(au mini, exactement...), Combien }
	for i = 0, 14 do
		dlgCritere1:GetWindowName('prendre'..i):Append("exactement");
		dlgCritere1:GetWindowName('prendre'..i):Append("au maximum");
		dlgCritere1:GetWindowName('prendre'..i):Append("au minimum");
		dlgCritere1:GetWindowName('disciplinesproposees'..i):Clear();
		dlgCritere1:GetWindowName('disciplinesproposees'..i):Append('*');
		for j = 1, #matrice.discipline do
			dlgCritere1:GetWindowName('disciplinesproposees'..i):Append(matrice.discipline[j].Code);
		end
	end
	if matrice.comboTypePoint == 'course' then
		dlgCritere1:MessageBox(
			"Vous devez définir un filtre pour chaque discipline.",
			"Paramétrage du critère", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;	
	end

	for i = 0, 14 do
		if #matrice.table_critere > 0 and i < #matrice.table_critere then
			if string.find(matrice.table_critere[(i+1)].Combien, 'sur') then
				local ar = matrice.table_critere[(i+1)].Combien:Split('sur');
				if #ar == 2 then
					matrice.table_critere[(i+1)].Combien = ar[1]..' sur '..ar[2];
				end
			end
			dlgCritere1:GetWindowName('disciplineschoisies'..i):SetValue(matrice.table_critere[(i+1)].Discipline);
			dlgCritere1:GetWindowName('prendre'..i):SetValue(matrice.table_critere[(i+1)].Prendre);
			dlgCritere1:GetWindowName('combien'..i):SetValue(matrice.table_critere[(i+1)].Combien);
		end
		if string.len(dlgCritere1:GetWindowName('disciplineschoisies'..i):GetValue()) > 0 then
			dlgCritere1:GetWindowName('prendre'..i):Enable(true);
			dlgCritere1:GetWindowName('combien'..i):Enable(true);
		else
			dlgCritere1:GetWindowName('prendre'..i):Enable(false);
			dlgCritere1:GetWindowName('combien'..i):Enable(false);
		end
	end

	-- Bind
	tbcriteretype1:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = dlgCritere1;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgCritere1:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgCritere1();
			matrice.action = 'close';
		end
		, btnValider);
		
	tbcriteretype1:Bind(eventType.MENU, 
		function(evt)
			if dlgCritere1:MessageBox(
				"Voulez vous effacer ce critère de calcul ?\nVous devrez redéfinir un critère le cas échéant.", 
				"Confirmation !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
				) ~= msgBoxStyle.YES then
					return;
			end
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like 'numTypeCritere%' Or Cle Like '%critere%'";
			base:Query(cmd);
			matrice.numTypeCritere = 0;
			RempliTableauMatrice();
			dlgCritere1:MessageBox(
					"RAZ du critère de calcul OK !!!",
					"RAZ du critère de calcul", 
					msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
					) 
			dlgCritere1:EndModal(idButton.OK)
		end
		, btnRAZ);
	tbcriteretype1:Bind(eventType.MENU, function(evt) dlgCritere1:EndModal(idButton.CANCEL)	end, btnRetour);
	for i = 0, 14 do

		dlgCritere1:Bind(eventType.CHECKBOX, 
			function(evt) 
				if dlgCritere1:GetWindowName('chk'..i):GetValue() == true then
					dlgCritere1:GetWindowName('chk'..i):SetValue(false);
					dlgCritere1:GetWindowName('disciplineschoisies'..i):SetValue('');
					dlgCritere1:GetWindowName('disciplinesproposees'..i):SetValue('');
					dlgCritere1:GetWindowName('prendre'..i):SetSelection(1);
					dlgCritere1:GetWindowName('combien'..i):SetValue('');
					dlgCritere1:Refresh();
				end
			end,
		dlgCritere1:GetWindowName('chk'..i))


		dlgCritere1:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere1:GetWindowName('disciplinesproposees'..i):GetValue()) > 0 then
					local idx = dlgCritere1:GetWindowName('disciplinesproposees'..i):GetSelection();
					local chaine = dlgCritere1:GetWindowName('disciplineschoisies'..i):GetValue();
					if chaine == '' then
						chaine = dlgCritere1:GetWindowName('disciplinesproposees'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere1:GetWindowName('disciplinesproposees'..i):GetValue();
					end
					dlgCritere1:GetWindowName('disciplineschoisies'..i):SetValue(chaine);
					dlgCritere1:GetWindowName('prendre'..i):SetSelection(1);
				else
					dlgCritere1:GetWindowName('disciplineschoisies'..i):SetValue('');
					dlgCritere1:GetWindowName('combien'..i):SetValue('');
				end
			end, 
			dlgCritere1:GetWindowName('disciplinesproposees'..i))
		dlgCritere1:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere1:GetWindowName('disciplineschoisies'..i):GetValue()) > 0 then
					dlgCritere1:GetWindowName('prendre'..i):Enable(true);
					dlgCritere1:GetWindowName('combien'..i):Enable(true);
				else
					dlgCritere1:GetWindowName('prendre'..i):Enable(false);
					dlgCritere1:GetWindowName('combien'..i):Enable(false);
				end
			end, 
			dlgCritere1:GetWindowName('disciplineschoisies'..i))
	end			
	dlgCritere1:ShowModal();
end

function OnSavedlgCritere2();	-- lecture et écriture des variables pour un critère de type 2
	-- pour le critère 1
	-- for i = 0, 14 do
		-- local prendre = dlgCritere1:GetWindowName('prendre'..i):GetValue();
		-- local discipline = dlgCritere1:GetWindowName('disciplineschoisies'..i):GetValue();
		-- local combien = dlgCritere1:GetWindowName('combien'..i):GetValue();
		-- local chaine = item..'|'..bloc..'|'..discipline..'|'..prendre..'|'..combien;
		-- if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- AddRowEvenement_Matrice('1critere'..(i+1), chaine);
		-- end
	-- end
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle Like 'numTypeCritere%' or Cle Like '%critere%')";
	base:Query(cmd);
	matrice.numTypeCritere = 2;
	if dlgCritere2:GetWindowName('disciplineschoisiesc0'):GetValue():len() > 0 then
		matrice.numTypeCritere = 3;
	end
	matrice.table_critere = {}
	local idxcritere = 0;
	for i = 0, 5 do
		local discipline = dlgCritere2:GetWindowName('disciplineschoisiesa'..i):GetValue();
		local prendre = dlgCritere2:GetWindowName('prendrea'..i):GetValue();
		local combien = dlgCritere2:GetWindowName('combiena'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		local chaine = '';
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- table.insert(matrice.table_critere, {Item = 'Course', Bloc = 1, Discipline = discipline, Prendre = prendre, Combien = combien})
			chaine = 'Course|1|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
		discipline = dlgCritere2:GetWindowName('disciplineschoisiesb'..i):GetValue();
		prendre = dlgCritere2:GetWindowName('prendreb'..i):GetValue();
		combien = dlgCritere2:GetWindowName('combienb'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- table.insert(matrice.table_critere, {Item = 'Course', Bloc = 2, Discipline = discipline, Prendre = prendre, Combien = combien})
			chaine = 'Course|2|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
		discipline = dlgCritere2:GetWindowName('disciplineschoisiesc'..i):GetValue();
		prendre = dlgCritere2:GetWindowName('prendrec'..i):GetValue();
		combien = dlgCritere2:GetWindowName('combienc'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- table.insert(matrice.table_critere, {Item = 'Manche', Bloc = 1, Discipline = discipline, Prendre = prendre, Combien = combien})
			chaine = 'Manche|1|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
		discipline = dlgCritere2:GetWindowName('disciplineschoisiesd'..i):GetValue();
		prendre = dlgCritere2:GetWindowName('prendred'..i):GetValue();
		combien = dlgCritere2:GetWindowName('combiend'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			-- table.insert(matrice.table_critere, {Item = 'Manche', Bloc = 2, Discipline = discipline, Prendre = prendre, Combien = combien})
			chaine = 'Manche|2|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
	end
	RempliTableauMatrice();
	LitMatriceCourses(false);
	GetCritere();
end

function AffichedlgCritere2()	-- boîte de dialogue pour un critère de type 2
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		dlgConfig:MessageBox(
			"Vous devez rajouter au moins une course\navant de définir un critère de calcul",
			"Merci de saisir une course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;
		return
	end
	matrice.numTypeCritere = 2;
	local arparams = {};
	dlgCritere2 = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Critères de calcul par bloc, par disciplines et par manches independantes', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgCritere2:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'criteretype2', 		-- Facultatif si le node_name est unique ...
		numTypeCritere = 2
	});
	-- Toolbar 
	assert(dlgCritere2:GetWindowName('tbcriteretype2') ~= nil);
	local tbcriteretype2 = dlgCritere2:GetWindowName('tbcriteretype2');
	tbcriteretype2:AddStretchableSpace();
	local btnValider = tbcriteretype2:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbcriteretype2:AddSeparator();
	local btnRAZ = tbcriteretype2:AddTool("RAZ critère", "./res/32x32_clear.png");
	tbcriteretype2:AddSeparator();
	local btnRetour = tbcriteretype2:AddTool("Retour", "./res/32x32_exit.png");
	tbcriteretype2:AddStretchableSpace();
	tbcriteretype2:Realize();
	
	LitMatriceCourses(false);
	local coursebloc1 = {};
	local coursebloc2 = {};
	local manchebloc1 = {};
	local manchebloc2 = {};
	local disciplinesproposeesa = {};
	local disciplinesproposeesb = {};
	for i = 1, #matrice.discipline do
		table.insert(disciplinesproposeesa, matrice.discipline[i].Code);
		table.insert(disciplinesproposeesb, matrice.discipline[i].Code);
	end
	for idx = #disciplinesproposeesa, 1, -1 do
		effacer = true;
		for i = 0, tMatrice_Courses:GetNbRows() -1 do
			if tMatrice_Courses:GetCellInt('Bloc', i) == 1 then
				if tMatrice_Courses:GetCell('Code_discipline', i) == disciplinesproposeesa[idx] then
					effacer = false;
				end
			end
		end
		if effacer == true then
			table.remove(disciplinesproposeesa, idx);
		end
	end
	for idx = #disciplinesproposeesb, 1, -1 do
		effacer = true;
		for i = 0, tMatrice_Courses:GetNbRows() -1 do
			if tMatrice_Courses:GetCellInt('Bloc', i) == 2 then
				if tMatrice_Courses:GetCell('Code_discipline', i) == disciplinesproposeesb[idx] then
					effacer = false;
				end
			end
		end
		if effacer == true then
			table.remove(disciplinesproposeesb, idx);
		end
	end
	if #disciplinesproposeesa > 0 then
		table.insert(disciplinesproposeesa, 1 , '*');
	end
	if #disciplinesproposeesb > 0 then
		table.insert(disciplinesproposeesb, 1 , '*');
	end

	GetCritere();
	for i = 0, 5 do
		for j = 1, #disciplinesproposeesa do
			dlgCritere2:GetWindowName('disciplinesproposeesa'..i):Append(disciplinesproposeesa[j]);
			dlgCritere2:GetWindowName('disciplinesproposeesc'..i):Append(disciplinesproposeesa[j]);
		end
		for j = 1, #disciplinesproposeesb do
			dlgCritere2:GetWindowName('disciplinesproposeesb'..i):Append(disciplinesproposeesb[j]);
			dlgCritere2:GetWindowName('disciplinesproposeesd'..i):Append(disciplinesproposeesb[j]);
		end
		dlgCritere2:GetWindowName('prendrea'..i):Append("exactement");
		dlgCritere2:GetWindowName('prendrea'..i):Append("au maximum");
		dlgCritere2:GetWindowName('prendrea'..i):Append("au minimum");
		dlgCritere2:GetWindowName('prendreb'..i):Append("exactement");
		dlgCritere2:GetWindowName('prendreb'..i):Append("au maximum");
		dlgCritere2:GetWindowName('prendreb'..i):Append("au minimum");
		dlgCritere2:GetWindowName('prendrec'..i):Append("exactement");
		dlgCritere2:GetWindowName('prendrec'..i):Append("au maximum");
		dlgCritere2:GetWindowName('prendrec'..i):Append("au minimum");
		dlgCritere2:GetWindowName('prendred'..i):Append("exactement");
		dlgCritere2:GetWindowName('prendred'..i):Append("au maximum");
		dlgCritere2:GetWindowName('prendred'..i):Append("au minimum");
		dlgCritere2:GetWindowName('disciplinesproposeesb'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('disciplinesproposeesd'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('disciplineschoisiesb'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('disciplineschoisiesd'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('prendreb'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('prendred'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('combienb'..i):Enable(matrice.bloc2);
		dlgCritere2:GetWindowName('combiend'..i):Enable(matrice.bloc2);
	end
	-- matrice.table_critere, {Critere = critere, TypeCritere = matrice.numTypeCritere, Item = item, Bloc = bloc, Discipline = discipline, Prendre = prendre, Combien = combien, NbCombien = nbcombien, Sur = sur}
	
	for j = 1, #matrice.table_critere do
		if matrice.table_critere[j].Item == 'Course' then
			if matrice.table_critere[j].Bloc == 1 then
				table.insert(coursebloc1, matrice.table_critere[j]);
			else
				table.insert(coursebloc2, matrice.table_critere[j]);
			end
		else
			if matrice.table_critere[j].Bloc == 1 then
				table.insert(manchebloc1, matrice.table_critere[j]);
			else
				table.insert(manchebloc2, matrice.table_critere[j]);
			end
		end
	end
	for i = 1, #coursebloc1 do
		dlgCritere2:GetWindowName('disciplineschoisiesa'..i-1):SetValue(coursebloc1[i].Discipline);
		dlgCritere2:GetWindowName('prendrea'..i-1):SetValue(coursebloc1[i].Prendre);
		dlgCritere2:GetWindowName('combiena'..i-1):SetValue(coursebloc1[i].Combien);

	end
	for i = 1, #coursebloc2 do
		dlgCritere2:GetWindowName('disciplineschoisiesb'..i-1):SetValue(coursebloc2[i].Discipline);
		dlgCritere2:GetWindowName('prendreb'..i-1):SetValue(coursebloc2[i].Prendre);
		dlgCritere2:GetWindowName('combienb'..i-1):SetValue(coursebloc2[i].Combien);
	end
	for i = 1, #manchebloc1 do
		dlgCritere2:GetWindowName('disciplineschoisiesc'..i-1):SetValue(manchebloc1[i].Discipline);
		dlgCritere2:GetWindowName('prendrec'..i-1):SetValue(manchebloc1[i].Prendre);
		dlgCritere2:GetWindowName('combienc'..i-1):SetValue(1);
	end
	for i = 1, #manchebloc2 do
		dlgCritere2:GetWindowName('disciplineschoisiesd'..i-1):SetValue(manchebloc2[i].Discipline);
		dlgCritere2:GetWindowName('prendred'..i-1):SetValue(manchebloc2[i].Prendre);
		dlgCritere2:GetWindowName('combiend'..i-1):SetValue(1);
	end
	for i = 0, 5 do
		dlgCritere2:GetWindowName('prendrea'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesa'..i):GetValue()) > 0);
		dlgCritere2:GetWindowName('prendreb'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesb'..i):GetValue()) > 0);
		dlgCritere2:GetWindowName('prendrec'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesc'..i):GetValue()) > 0);
		dlgCritere2:GetWindowName('prendred'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesd'..i):GetValue()) > 0);
		dlgCritere2:GetWindowName('combiena'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesa'..i):GetValue()) > 0);
		dlgCritere2:GetWindowName('combienb'..i):Enable(string.len(dlgCritere2:GetWindowName('disciplineschoisiesc'..i):GetValue()) > 0);
	end

	tbcriteretype2:Bind(eventType.MENU, function(evt) dlgCritere2:EndModal(idButton.CANCEL)	end, btnRetour);
	tbcriteretype2:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = dlgCritere2;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgCritere2:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgCritere2();
			matrice.action = 'close';
		end
		, btnValider);
		
	tbcriteretype2:Bind(eventType.MENU, 
		function(evt)
			if dlgCritere2:MessageBox(
				"Voulez vous effacer ce critère de calcul ?\nVous devrez redéfinir un critère le cas échéant.", 
				"Confirmation !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
				) ~= msgBoxStyle.YES then
					return;
			end
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like 'numTypeCritere%' Or Cle Like '%critere%'";
			base:Query(cmd);
			matrice.numTypeCritere = 0;
			RempliTableauMatrice();
			dlgCritere2:MessageBox(
					"RAZ du critère de calcul OK !!!",
					"Effacer le critère de calcul", 
					msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
					) 
			dlgCritere2:EndModal(idButton.OK)
		end
		, btnRAZ);
	for i = 0, 5 do
		dlgCritere2:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplinesproposeesa'..i):GetValue()) > 0 then
					local idx = dlgCritere2:GetWindowName('disciplinesproposeesa'..i):GetSelection();
					local chaine = dlgCritere2:GetWindowName('disciplineschoisiesa'..i):GetValue();
					if chaine == '' then
						dlgCritere2:GetWindowName('prendrea'..i):SetSelection(1);
						chaine = dlgCritere2:GetWindowName('disciplinesproposeesa'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere2:GetWindowName('disciplinesproposeesa'..i):GetValue();
					end
					dlgCritere2:GetWindowName('disciplineschoisiesa'..i):SetValue(chaine);
				else
					dlgCritere2:GetWindowName('disciplineschoisiesa'..i):SetValue('');
					dlgCritere2:GetWindowName('combiena'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplinesproposeesa'..i))
		dlgCritere2:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplinesproposeesb'..i):GetValue()) > 0 then
					local idx = dlgCritere2:GetWindowName('disciplinesproposeesb'..i):GetSelection();
					local chaine = dlgCritere2:GetWindowName('disciplineschoisiesb'..i):GetValue();
					if chaine == '' then
						dlgCritere2:GetWindowName('prendreb'..i):SetSelection(1);
						chaine = dlgCritere2:GetWindowName('disciplinesproposeesb'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere2:GetWindowName('disciplinesproposeesb'..i):GetValue();
					end
					dlgCritere2:GetWindowName('disciplineschoisiesb'..i):SetValue(chaine);
				else
					dlgCritere2:GetWindowName('disciplineschoisiesb'..i):SetValue('');
					dlgCritere2:GetWindowName('combienb'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplinesproposeesb'..i))

		dlgCritere2:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplinesproposeesc'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('combienc'..i):SetValue(1);
					local idx = dlgCritere2:GetWindowName('disciplinesproposeesc'..i):GetSelection();
					local chaine = dlgCritere2:GetWindowName('disciplineschoisiesc'..i):GetValue();
					if chaine == '' then
						dlgCritere2:GetWindowName('prendrec'..i):SetSelection(1);
						chaine = dlgCritere2:GetWindowName('disciplinesproposeesc'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere2:GetWindowName('disciplinesproposeesc'..i):GetValue();
					end
					dlgCritere2:GetWindowName('disciplineschoisiesc'..i):SetValue(chaine);
				else
					dlgCritere2:GetWindowName('disciplineschoisiesc'..i):SetValue('');
					dlgCritere2:GetWindowName('combienc'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplinesproposeesc'..i))

		dlgCritere2:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplinesproposeesd'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('combiend'..i):SetValue(1);
					local idx = dlgCritere2:GetWindowName('disciplinesproposeesd'..i):GetSelection();
					local chaine = dlgCritere2:GetWindowName('disciplineschoisiesd'..i):GetValue();
					if chaine == '' then
						dlgCritere2:GetWindowName('prendred'..i):SetSelection(1);
						chaine = dlgCritere2:GetWindowName('disciplinesproposeesd'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere2:GetWindowName('disciplinesproposeesd'..i):GetValue();
					end
					dlgCritere2:GetWindowName('disciplineschoisiesd'..i):SetValue(chaine);
				else
					dlgCritere2:GetWindowName('disciplineschoisiesd'..i):SetValue('');
					dlgCritere2:GetWindowName('combiend'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplinesproposeesd'..i))


		dlgCritere2:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplineschoisiesa'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('prendrea'..i):Enable(true);
					dlgCritere2:GetWindowName('combiena'..i):Enable(true);
				else
					dlgCritere2:GetWindowName('prendrea'..i):Enable(false);
					dlgCritere2:GetWindowName('combiena'..i):Enable(false);
				end
			end, 
			dlgCritere2:GetWindowName('disciplineschoisiesa'..i))

		dlgCritere2:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplineschoisiesb'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('prendreb'..i):Enable(true);
					dlgCritere2:GetWindowName('combienb'..i):Enable(true);
				else
					dlgCritere2:GetWindowName('prendreb'..i):Enable(false);
					dlgCritere2:GetWindowName('combienb'..i):Enable(false);
				end
			end, 
			dlgCritere2:GetWindowName('disciplineschoisiesb'..i))

		dlgCritere2:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplineschoisiesc'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('combienc'..i):SetValue('1');
					dlgCritere2:GetWindowName('prendrec'..i):Enable(true);
				else
					dlgCritere2:GetWindowName('prendrec'..i):Enable(false);
					dlgCritere2:GetWindowName('combienc'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplineschoisiesc'..i))

		dlgCritere2:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere2:GetWindowName('disciplineschoisiesd'..i):GetValue()) > 0 then
					dlgCritere2:GetWindowName('combiend'..i):SetValue('1');
					dlgCritere2:GetWindowName('prendred'..i):Enable(true);
				else
					dlgCritere2:GetWindowName('prendred'..i):Enable(false);
					dlgCritere2:GetWindowName('combiend'..i):SetValue('');
				end
			end, 
			dlgCritere2:GetWindowName('disciplineschoisiesd'..i))
	end			
	dlgCritere2:ShowModal();
end

function OnSavedlgCritere4();	-- lecture et écriture des variables pour un critère de type 3 ou 4
	-- c'est le dernier type de critère validé qui donne la variable matrice.numTypeCritere
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle Like 'numTypeCritere%' or Cle Like '%critere%')";
	base:Query(cmd);
	matrice.numTypeCritere = 4;
	idxcritere = 0;
	for i = 0, 5 do
		local discipline = dlgCritere4:GetWindowName('disciplineschoisiesa'..i):GetValue();
		local prendre = dlgCritere4:GetWindowName('prendrea'..i):GetValue();
		local combien = dlgCritere4:GetWindowName('combiena'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		local chaine = '';
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			chaine = 'Course|1|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
		discipline = dlgCritere4:GetWindowName('disciplineschoisiesb'..i):GetValue();
		prendre = dlgCritere4:GetWindowName('prendreb'..i):GetValue();
		combien = dlgCritere4:GetWindowName('combienb'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			chaine = 'Course|2|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
	end
	for i = 0, 5 do
		local discipline = dlgCritere4:GetWindowName('disciplineschoisiesx'..i):GetValue();
		local prendre = dlgCritere4:GetWindowName('prendrex'..i):GetValue();
		local combien = dlgCritere4:GetWindowName('combienx'..i):GetValue();
		combien = string.gsub(combien, "%s+", "")
		local chaine = '';
		if prendre:len() > 0 and discipline:len() > 0 and combien:len() > 0 then
			chaine = 'Manche|1|'..discipline..'|'..prendre..'|'..combien;
			idxcritere = idxcritere + 1;
			AddRowEvenement_Matrice(matrice.numTypeCritere..'critere'..idxcritere, chaine);
		end
	end

	RempliTableauMatrice();
	dlgCritere4:MessageBox(
			"Enregistrement OK !!!",
			"Paramétrage du critère", 
			msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
			) 
	dlgCritere4:EndModal(idButton.CANCEL)
end

function AffichedlgCritere4()	-- boîte de dialogue pour un critère de type 3 ou 4 selon qu'il y a des manches 'flotantes' ou pas
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		dlgConfig:MessageBox(
			"Vous devez rajouter au moins une course\navant de définir un critère de calcul",
			"Merci de saisir une course", 
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			) ;
		return
	end
	local entree_numTypeCritere = 4;
	dlgCritere4 = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Critères de calculs avec gestion des blocs et des manches indépendantes dans les blocs', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgCritere4:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'criteretype2', 		-- Facultatif si le node_name est unique ...
		numTypeCritere = entree_numTypeCritere
	});

	-- Toolbar 
	local tbdlgCritere4 = dlgCritere4:GetWindowName('tbcriteretype2');
	tbdlgCritere4:AddStretchableSpace();
	local btnValider = tbdlgCritere4:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbdlgCritere4:AddSeparator();
	local btnRAZ = tbdlgCritere4:AddTool("RAZ critère", "./res/32x32_clear.png");
	tbdlgCritere4:AddSeparator();
	local btnRetour = tbdlgCritere4:AddTool("Retour", "./res/32x32_exit.png");
	tbdlgCritere4:AddStretchableSpace();
	tbdlgCritere4:Realize();
	
	LitMatriceCourses(false);
	
	local disciplinesproposeesx = {};
	local disciplinesx = {};
	local disciplinesproposeesa = {};
	local disciplinesproposeesb = {};
	
	for i = 0, tMatrice_Courses:GetNbRows() -1 do
		local discipline = tMatrice_Courses:GetCell('Code_discipline', i);
		if not disciplinesx[discipline] then
			table.insert(disciplinesproposeesa, discipline);
			table.insert(disciplinesproposeesb, discipline);
			table.insert(disciplinesproposeesx, discipline);
			disciplinesx[discipline] = {};
		end
	end
	table.insert(disciplinesproposeesx, 1, '*');
	table.insert(disciplinesproposeesa, 1, '*');
	table.insert(disciplinesproposeesb, 1, '*');
	if not matrice.bloc2 then
		disciplinesproposeesb = {};
	end
	for idx = #disciplinesproposeesa, 2, -1 do
		effacer = true;
		for i = 0, tMatrice_Courses:GetNbRows() -1 do
			if tMatrice_Courses:GetCellInt('Bloc', i) == 1 then
				if tMatrice_Courses:GetCell('Code_discipline', i) == disciplinesproposeesa[idx] then
					effacer = false;
					break;
				end
			end
		end
		if effacer == true then
			table.remove(disciplinesproposeesa, idx);
		end
	end
	for idx = #disciplinesproposeesb, 2, -1 do
		effacer = true;
		for i = 0, tMatrice_Courses:GetNbRows() -1 do
			if tMatrice_Courses:GetCellInt('Bloc', i) == 2 then
				if tMatrice_Courses:GetCell('Code_discipline', i) == disciplinesproposeesb[idx] then
					effacer = false;
					break;
				end
			end
		end
		if effacer == true then
			table.remove(disciplinesproposeesb, idx);
		end
	end
	for i = 0, 5 do
		dlgCritere4:GetWindowName('disciplinesproposeesa'..i):Clear();
		dlgCritere4:GetWindowName('disciplinesproposeesb'..i):Clear();
		dlgCritere4:GetWindowName('disciplinesproposeesx'..i):Clear();
		for j = 1, #disciplinesproposeesa do
			dlgCritere4:GetWindowName('disciplinesproposeesa'..i):Append(disciplinesproposeesa[j]);
		end
		for j = 1, #disciplinesproposeesb do
			dlgCritere4:GetWindowName('disciplinesproposeesb'..i):Append(disciplinesproposeesb[j]);
		end
		for j = 1, #disciplinesproposeesx do
			dlgCritere4:GetWindowName('disciplinesproposeesx'..i):Append(disciplinesproposeesx[j]);
		end
		dlgCritere4:GetWindowName('prendrea'..i):Append("exactement");
		dlgCritere4:GetWindowName('prendrea'..i):Append("au maximum");
		dlgCritere4:GetWindowName('prendrea'..i):Append("au minimum");
		dlgCritere4:GetWindowName('prendreb'..i):Append("exactement");
		dlgCritere4:GetWindowName('prendreb'..i):Append("au maximum");
		dlgCritere4:GetWindowName('prendreb'..i):Append("au minimum");
		dlgCritere4:GetWindowName('prendrex'..i):Append("exactement");
		dlgCritere4:GetWindowName('prendrex'..i):Append("au maximum");
		dlgCritere4:GetWindowName('prendrex'..i):Append("au minimum");
	end
	
	-- récupérer les valeurs pour chaque ligne. On part de la ligne 0
	local arrayg1 = {};
	local arrayd1 = {};
	local arrayx = {};
	for i = 0, 5 do
		local idx = 'critereType4aLigne'..i;
		arrayg1[idx] = GetValue('critereType4aLigne'..i, '');
		if string.len(arrayg1[idx]) > 1 then
			local tLigne = arrayg1['critereType4aLigne'..i]:Split('|');
			for idx = 1, #tLigne do
				dlgCritere4:GetWindowName('disciplineschoisiesa'..i):SetValue(tLigne[2]);
				dlgCritere4:GetWindowName('prendrea'..i):SetValue(tLigne[1]);
				dlgCritere4:GetWindowName('combiena'..i):SetValue(tLigne[3]);
			end
		end
		if string.len(dlgCritere4:GetWindowName('disciplineschoisiesa'..i):GetValue()) > 0 then
			dlgCritere4:GetWindowName('prendrea'..i):Enable(true);
			dlgCritere4:GetWindowName('combiena'..i):Enable(true);
		else
			dlgCritere4:GetWindowName('prendrea'..i):Enable(false);
			dlgCritere4:GetWindowName('combiena'..i):Enable(false);
		end
		-- droite
		local idx = 'critereType4bLigne'..i;
		arrayd1[idx] = GetValue('critereType4bLigne'..i, '');
		if string.len(arrayd1[idx]) > 1 then
			local tLigne = matrice['critereType4bLigne'..i]:Split('|');
			for idx = 1, #tLigne do
				dlgCritere4:GetWindowName('disciplineschoisiesb'..i):SetValue(tLigne[2]);
				dlgCritere4:GetWindowName('prendreb'..i):SetValue(tLigne[1]);
				dlgCritere4:GetWindowName('combienb'..i):SetValue(tLigne[3]);
			end
		end
		if string.len(dlgCritere4:GetWindowName('disciplineschoisiesb'..i):GetValue()) > 0 then
			dlgCritere4:GetWindowName('prendreb'..i):Enable(true);
			dlgCritere4:GetWindowName('combienb'..i):Enable(true);
		else
			dlgCritere4:GetWindowName('prendreb'..i):Enable(false);
			dlgCritere4:GetWindowName('combienb'..i):Enable(false);
		end

		-- les manches
		if dlgCritere4:GetWindowName('disciplineschoisiesx'..i) then
			arrayx[idx] = GetValue('critereType4xLigne'..i, '');
			if string.len(arrayx[idx]) > 1 then
				local tLigne = matrice['critereType4xLigne'..i]:Split('|');
				for idx = 1, #tLigne do
					dlgCritere4:GetWindowName('disciplineschoisiesx'..i):SetValue(tLigne[2]);
					dlgCritere4:GetWindowName('prendrex'..i):SetValue(tLigne[1]);
					dlgCritere4:GetWindowName('combienx'..i):SetValue(tLigne[3]);
				end
			end
		end
	end
	for i = 0, 5 do
		dlgCritere4:GetWindowName('disciplinesproposeesb'..i):Enable(matrice.bloc2);
		dlgCritere4:GetWindowName('disciplineschoisiesb'..i):Enable(matrice.bloc2);
		dlgCritere4:GetWindowName('prendreb'..i):Enable(matrice.bloc2);
	end
	dlgCritere4:Refresh();

	-- Bind
	tbdlgCritere4:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = dlgCritere4;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgCritere4:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			matrice.numTypeCritere = 4;
			OnSavedlgCritere4();
			matrice.action = 'close';
		end
		, btnValider);
		
	tbdlgCritere4:Bind(eventType.MENU, 
		function(evt)
			if dlgCritere4:MessageBox(
				"Voulez vous effacer ce critère de calcul ?\nVous devrez redéfinir un critère le cas échéant.", 
				"Confirmation !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
				) ~= msgBoxStyle.YES then
					return;
			end
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like 'numTypeCritere%' Or Cle Like '%critere%'";
			base:Query(cmd);
			matrice.numTypeCritere = 0;
			RempliTableauMatrice();
			dlgCritere4:MessageBox(
					"RAZ du critère de calcul OK !!!",
					"Effacer le critère de calcul", 
					msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
					) 
			dlgCritere4:EndModal(idButton.OK)
		end
		, btnRAZ);
	tbdlgCritere4:Bind(eventType.MENU, function(evt) dlgCritere4:EndModal(idButton.CANCEL) end, btnRetour);
	for i = 0, 5 do
		dlgCritere4:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere4:GetWindowName('disciplinesproposeesa'..i):GetValue()) > 0 then
					local idx = dlgCritere4:GetWindowName('disciplinesproposeesa'..i):GetSelection();
					local chaine = dlgCritere4:GetWindowName('disciplineschoisiesa'..i):GetValue();
					if chaine == '' then
						chaine = dlgCritere4:GetWindowName('disciplinesproposeesa'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere4:GetWindowName('disciplinesproposeesa'..i):GetValue();
					end
					dlgCritere4:GetWindowName('disciplineschoisiesa'..i):SetValue(chaine);
				else
					dlgCritere4:GetWindowName('disciplineschoisiesa'..i):SetValue('');
					dlgCritere4:GetWindowName('combiena'..i):SetValue('');
				end
			end, 
			dlgCritere4:GetWindowName('disciplinesproposeesa'..i))
		dlgCritere4:Bind(eventType.COMBOBOX, 
			function(evt) 
				if string.len(dlgCritere4:GetWindowName('disciplinesproposeesb'..i):GetValue()) > 0 then
					local idx = dlgCritere4:GetWindowName('disciplinesproposeesb'..i):GetSelection();
					local chaine = dlgCritere4:GetWindowName('disciplineschoisiesb'..i):GetValue();
					if chaine == '' then
						chaine = dlgCritere4:GetWindowName('disciplinesproposeesb'..i):GetValue();
					else
						chaine = chaine..','..dlgCritere4:GetWindowName('disciplinesproposeesb'..i):GetValue();
					end
					dlgCritere4:GetWindowName('disciplineschoisiesb'..i):SetValue(chaine);
				else
					dlgCritere4:GetWindowName('disciplineschoisiesb'..i):SetValue('');
					dlgCritere4:GetWindowName('combienb'..i):SetValue('');
				end
			end, 
			dlgCritere4:GetWindowName('disciplinesproposeesb'..i))

		dlgCritere4:Bind(eventType.COMBOBOX, 
			function(evt) 
				if dlgCritere4:GetWindowName('disciplinesproposeesx'..i) then
					if string.len(dlgCritere4:GetWindowName('disciplinesproposeesx'..i):GetValue()) > 0 then
						local idx = dlgCritere4:GetWindowName('disciplinesproposeesx'..i):GetSelection();
						local chaine = dlgCritere4:GetWindowName('disciplineschoisiesx'..i):GetValue();
						if chaine == '' then
							chaine = dlgCritere4:GetWindowName('disciplinesproposeesx'..i):GetValue();
						else
							chaine = chaine..','..dlgCritere4:GetWindowName('disciplinesproposeesx'..i):GetValue();
						end
						dlgCritere4:GetWindowName('disciplineschoisiesx'..i):SetValue(chaine);
					else
						dlgCritere4:GetWindowName('disciplineschoisiesx'..i):SetValue('');
						dlgCritere4:GetWindowName('combienx'..i):SetValue('');
					end
				end
			end, 
			dlgCritere4:GetWindowName('disciplinesproposeesx'..i))

		dlgCritere4:Bind(eventType.TEXT, 
			function(evt) 
				if dlgCritere4:GetWindowName('disciplineschoisiesa'..i):GetValue():len() > 0 then
					dlgCritere4:GetWindowName('prendrea'..i):Enable(true);
					dlgCritere4:GetWindowName('combiena'..i):Enable(true);
					if dlgCritere4:GetWindowName('prendrea'..i):GetValue():len() == 0 then
						dlgCritere4:GetWindowName('prendrea'..i):SetSelection(1);
					end
				else
					dlgCritere4:GetWindowName('prendrea'..i):Enable(false);
					dlgCritere4:GetWindowName('combiena'..i):Enable(false);
				end
			end, 
			dlgCritere4:GetWindowName('disciplineschoisiesa'..i))

		dlgCritere4:Bind(eventType.TEXT, 
			function(evt) 
				if string.len(dlgCritere4:GetWindowName('disciplineschoisiesb'..i):GetValue()) > 0 then
					dlgCritere4:GetWindowName('prendreb'..i):Enable(true);
					dlgCritere4:GetWindowName('combienb'..i):Enable(true);
					if dlgCritere4:GetWindowName('prendreb'..i):GetValue():len() == 0 then
						dlgCritere4:GetWindowName('prendreb'..i):SetSelection(1);
					end
				else
					dlgCritere4:GetWindowName('prendreb'..i):Enable(false);
					dlgCritere4:GetWindowName('combienb'..i):Enable(false);
				end
			end, 
			dlgCritere4:GetWindowName('disciplineschoisiesb'..i))

		dlgCritere4:Bind(eventType.TEXT, 
			function(evt)
				if string.len(dlgCritere4:GetWindowName('disciplineschoisiesx'..i):GetValue()) > 0 then
					dlgCritere4:GetWindowName('prendrex'..i):Enable(true);
					dlgCritere4:GetWindowName('combienx'..i):Enable(true);
					if dlgCritere4:GetWindowName('prendrex'..i):GetValue():len() == 0 then
						dlgCritere4:GetWindowName('prendrex'..i):SetSelection(1);
					end
				else
					dlgCritere4:GetWindowName('prendrex'..i):Enable(false);
					dlgCritere4:GetWindowName('combienx'..i):Enable(false);
				end

			end, 
			dlgCritere4:GetWindowName('disciplineschoisiesx'..i))
	end			
	dlgCritere4:ShowModal();
end

function OnSavedlgConfigurationSupport();	-- lecture et écriture des paramètres des courses 'inclusion' / 'exclusion' des coureurs
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = 'Evenement_support'";
	base:Query(cmd);
	matrice.support_inclusion = tonumber(dlgConfigurationSupport:GetWindowName('gauchecode'):GetValue()) or 0;
	matrice.support_exclusion = tonumber(dlgConfigurationSupport:GetWindowName('droitecode'):GetValue()) or 0;
	if matrice.support_inclusion > 0 then
		if dlgConfigurationSupport:GetWindowName('gauchechksupport'):GetValue() == false then
			matrice.support_inclusion = matrice.support_inclusion * -1;
		end
	end
	matrice.support_flaguer = 0;
	if matrice.support_exclusion > 0 then
		if dlgConfigurationSupport:GetWindowName('droitechksupport'):GetValue() == false then
			matrice.support_exclusion = matrice.support_exclusion * -1;
		end
		if dlgConfigurationSupport:GetWindowName('droitechkflaguer'):GetValue() == true then
			matrice.support_flaguer = 1;
		end
	end
	AddRowEvenement_Matrice('Evenement_support', matrice.support_inclusion..','..matrice.support_exclusion);
	AddRowEvenement_Matrice('Evenement_support_flaguer', matrice.support_flaguer);
end

function OnChangeCourseSupport(ou)
	if string.len(dlgConfigurationSupport:GetWindowName(ou..'code'):GetValue()) == 0 then
		dlgConfigurationSupport:GetWindowName(ou..'titre'):SetValue('');
		return;
	else
		base:TableLoad(tEvenement, 'Select * From Evenement Where Code = '..tonumber(dlgConfigurationSupport:GetWindowName(ou..'code'):GetValue()));
		if tEvenement:GetNbRows() > 0 then
			dlgConfigurationSupport:GetWindowName(ou..'titre'):SetValue(tEvenement:GetCell('Nom', 0));
		else
			dlgConfigurationSupport:GetWindowName(ou..'titre'):SetValue('????');
		end
	end
end

function AffichedlgConfigurationSupport()	-- boîte de dialogue des paramètres des courses 'inclusion' / 'exclusion' des coureurs
	dlgConfigurationSupport = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Courses support (inclusion - exclusion des coureurs du Challenge)', 
		icon='./res/32x32_ffs.png'
		});

	dlgConfigurationSupport:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'coursesupport'
		})
	
	-- Toolbar 
	local tbcoursesupport = dlgConfigurationSupport:GetWindowName('tbcoursesupport');
	tbcoursesupport:AddStretchableSpace();
	local btnValider = tbcoursesupport:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbcoursesupport:AddSeparator();
	local btnRetour = tbcoursesupport:AddTool("Retour", "./res/32x32_exit.png");
	tbcoursesupport:AddStretchableSpace();
	tbcoursesupport:Realize();

	for i = 1, 3 do
		dlgConfigurationSupport:GetWindowName('gauchesource'..i):Append('');	
		dlgConfigurationSupport:GetWindowName('gauchesource'..i):Append('Groupe');	
		dlgConfigurationSupport:GetWindowName('gauchesource'..i):Append('Equipe');	
		dlgConfigurationSupport:GetWindowName('gauchesource'..i):Append('Critere');	
		dlgConfigurationSupport:GetWindowName('gauchedestination'..i):Append('');	
		dlgConfigurationSupport:GetWindowName('gauchedestination'..i):Append('Groupe');	
		dlgConfigurationSupport:GetWindowName('gauchedestination'..i):Append('Equipe');	
		dlgConfigurationSupport:GetWindowName('gauchedestination'..i):Append('Critere');	
		dlgConfigurationSupport:GetWindowName('droitesource'..i):Append('');	
		dlgConfigurationSupport:GetWindowName('droitesource'..i):Append('Groupe');	
		dlgConfigurationSupport:GetWindowName('droitesource'..i):Append('Equipe');	
		dlgConfigurationSupport:GetWindowName('droitesource'..i):Append('Critere');	
		dlgConfigurationSupport:GetWindowName('droitedestination'..i):Append('');	
		dlgConfigurationSupport:GetWindowName('droitedestination'..i):Append('Groupe');	
		dlgConfigurationSupport:GetWindowName('droitedestination'..i):Append('Equipe');	
		dlgConfigurationSupport:GetWindowName('droitedestination'..i):Append('Critere');	
	end
	
	-- variables
	if matrice.support_inclusion > 0 then
		dlgConfigurationSupport:GetWindowName('gauchechksupport'):SetValue(true);
	end
	if math.abs(matrice.support_inclusion) > 0 then
		dlgConfigurationSupport:GetWindowName('gauchecode'):SetValue(math.abs(matrice.support_inclusion));
		base:TableLoad(tEvenement, 'Select * From Evenement Where Code = '..math.abs(matrice.support_inclusion));
		dlgConfigurationSupport:GetWindowName('gauchetitre'):SetValue(tEvenement:GetCell('Nom', 0));
	end
	if matrice.support_exclusion > 0 then
		dlgConfigurationSupport:GetWindowName('droitechksupport'):SetValue(true);
	end
	if math.abs(matrice.support_exclusion) > 0 then
		dlgConfigurationSupport:GetWindowName('droitecode'):SetValue(math.abs(matrice.support_exclusion));;
		base:TableLoad(tEvenement, 'Select * From Evenement Where Code = '..math.abs(matrice.support_exclusion));
		dlgConfigurationSupport:GetWindowName('droitetitre'):SetValue(tEvenement:GetCell('Nom', 0));
	end
	if matrice.support_flaguer == 0 then
		dlgConfigurationSupport:GetWindowName('droitechkflaguer'):SetValue(false);;
	else
		dlgConfigurationSupport:GetWindowName('droitechkflaguer'):SetValue(true);;
	end
	
	-- Bind
	dlgConfigurationSupport:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = dlgConfigurationSupport;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgConfigurationSupport:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgConfigurationSupport();
			matrice.action = 'close';
		end
		, btnValider);		
	dlgConfigurationSupport:Bind(eventType.TEXT, 
		function(evt)
			OnChangeCourseSupport('gauche');
		end
		, dlgConfigurationSupport:GetWindowName('gauchecode'));
	dlgConfigurationSupport:Bind(eventType.TEXT, 
		function(evt)
			OnChangeCourseSupport('droite');
		end
		, dlgConfigurationSupport:GetWindowName('droitecode'));

	dlgConfigurationSupport:Bind(eventType.MENU, 
		function(evt) 
			dlgConfigurationSupport:EndModal(idButton.CANCEL) 
		end, btnRetour);
	
	dlgConfigurationSupport:ShowModal();
end

function OnSavedlgCopycolonnes();	-- lecture et modification des colonnes pour chaque coureur pour toutes les courses de la matrice  
	local colsource = dlgCopycolonnes:GetWindowName('copycolsource'):GetValue();
	local coldestination = dlgCopycolonnes:GetWindowName('copycoldestination'):GetValue();
	local propagercolonne = dlgCopycolonnes:GetWindowName('propagercolsource'):GetValue();

	if propagercolonne:len() > 0 then
		local strcodes = dlgCopycolonnes:GetWindowName('propagercoureur'):GetValue();
		dlgCopycolonnes:EndModal();
		AffichedlgPropagation(propagercolonne, strcodes);
		return;
	end
	if matrice.copySource then	-- on recopie le contenu de la colonne source de la course dans la colonne destination dans toutes les courses de la matrice
		base:TableLoad(tResultat, 'Select * From Resultat Where Code_evenement = '..matrice.copySource);
		for i = 1, tResultat:GetNbRows() -1 do
			local code_coureur = tResultat:GetCell('Code_coureur', i);
			local valeur = tResultat:GetCell(colsource, i);
			cmd = 'Update Resultat Set '..coldestination.." = '"..valeur.."' \n"..
				' Where Code_evenement In('..matrice.Evenement_selection..') \n'..
				" And Code_coureur = '"..code_coureur.."' \n";
			if matrice.debug == true then
				adv.Alert(cmd);
			end
			base:Query(cmd);
		end
	end
	local copydata = dlgCopycolonnes:GetWindowName('copydata'):GetValue():Trim();
	local copycoldestination = dlgCopycolonnes:GetWindowName('copycoldestination'):GetValue();
	local mettre = dlgCopycolonnes:GetWindowName('mettre'):GetValue();
	local destination = dlgCopycolonnes:GetWindowName('destination'):GetValue();
	if mettre:len() > 0 and destination:len() > 0 then
		local virgule = '';
		local chaine = '';
		for i = 1, tCategPresentes:GetNbRows() do
			if dlgCopycolonnes:GetWindowName('chk'..i):GetValue() == true then
				chaine = chaine..virgule..tCategPresentes:GetCell('Categ', i-1);
				virgule = "','";
			end
		end
		if chaine:len() > 0 then
			cmd = 'Update Resultat Set '..destination.." = '"..mettre.."' "..
				' Where Code_evenement In('..matrice.Evenement_selection..") and categ In('"..chaine.."')";
			base:Query(cmd);
		end
		return;
	end

	if string.len(copydata) > 0 then
		cmd = 'Update Resultat Set '..coldestination.." = '"..copydata.."' "..
			' Where Code_evenement In('..matrice.Evenement_selection..') ';
		if matrice.debug == true then
			adv.Alert(cmd);
		end
		base:Query(cmd);
	elseif (copycoldestination ~= destination) or (copydata:len() == 0 and mettre:len() == 0) then
		if app.GetAuiFrame():MessageBox(
			"Voulez-vous remettre à blanc le contenu de la colonne "..coldestination..'\npour toutes les courses incluses dans la matrice ?', 
			"Attention !!!",
			msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
			) == msgBoxStyle.YES then
			local cmd = 'Update Resultat Set '..coldestination.." = NULL "..
				' Where Code_evenement In('..matrice.Evenement_selection..') ';
			base:Query(cmd);
		end
	end
end

function OnChangeDataCopycolonnes()
	if string.len(dlgCopycolonnes:GetWindowName('copydata'):GetValue()) > 0 then
		dlgCopycolonnes:GetWindowName('copycolsource'):SetValue('');
	else
		dlgCopycolonnes:GetWindowName('copycolsource'):SetValue('Groupe');
	end
end

function OnChangeCourseCopycolonnes()
	matrice.copySource = nil;
	if string.len(dlgCopycolonnes:GetWindowName('copycoursecode'):GetValue()) == 0 then
		dlgCopycolonnes:GetWindowName('copycoursetitre'):SetValue('')
		dlgCopycolonnes:GetWindowName('copydata'):SetValue('')
		return;
	end
	-- dlgCopycolonnes:GetWindowName('copydata'):Enable(false);
	base:TableLoad(tEvenement, "Select * From Evenement Where Code = "..tonumber(dlgCopycolonnes:GetWindowName('copycoursecode'):GetValue())..' And Not Code_activite = "CHA-CMB"');
	if tEvenement:GetNbRows() > 0 then
		dlgCopycolonnes:GetWindowName('copycoursetitre'):SetValue(tEvenement:GetCell('Nom', 0));
		matrice.copySource = tEvenement:GetCell('Code', 0);
	else
		dlgCopycolonnes:GetWindowName('copycoursetitre'):SetValue('????');
		-- dlgCopycolonnes:GetWindowName('copydata'):Enable(false);
	end
end
function AfficheDataPropagation(idx_start)
	local index = idx_start;
	for i = 1, 20 do
		dlgPropagation:GetWindowName('nom'..i):SetValue('');
		for idx = 1, 5 do
			dlgPropagation:GetWindowName('rb'..idx..'_'..i):SetLabel('');
		end
		dlgPropagation:GetWindowName('nom'..i):Enable(true);
		dlgPropagation:GetWindowName('rb1_'..i):Enable(true);
		dlgPropagation:GetWindowName('rb2_'..i):Enable(true);
		dlgPropagation:GetWindowName('rb3_'..i):Enable(true);
		dlgPropagation:GetWindowName('rb4_'..i):Enable(true);
		dlgPropagation:GetWindowName('rb5_'..i):Enable(true);
		if idx_start  <= #tCodeCoureur then
			if tCodeCoureur[index] then
				local code_coureur = tCodeCoureur[index];
				local identite = tPropagation[code_coureur].Identite;
				dlgPropagation:GetWindowName('nom'..i):SetValue(identite);
				for idx = 1, 5 do
					if tPropagation[code_coureur]['Valeur'..idx] then
						dlgPropagation:GetWindowName('rb'..idx..'_'..i):SetLabel(tPropagation[code_coureur]['Valeur'..idx]);
					end
				end
				local nomx = dlgPropagation:GetWindowName('nom'..i):GetValue();
			end
		else
			dlgPropagation:GetWindowName('nom'..i):Enable(false);
			dlgPropagation:GetWindowName('rb1_'..i):Enable(false);
			dlgPropagation:GetWindowName('rb2_'..i):Enable(false);
			dlgPropagation:GetWindowName('rb3_'..i):Enable(false);
			dlgPropagation:GetWindowName('rb4_'..i):Enable(false);
			dlgPropagation:GetWindowName('rb5_'..i):Enable(false);
		end
		index = index + 1;
	end
end

function AffichedlgPropagation(colonne, codes)
	matrice.copySource = nil;
	dlgPropagation = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Copier le contenu des colonnes dans les courses de la matrice', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgPropagation:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'propagation';
	});
	dlgPropagation:GetWindowName('titre'):SetLabel('Colonne '..colonne..' - Il existe des valeurs différentes pour les coureurs suivants\nCliquez sur la valeur à propager.')
	local cmd = 'SELECT * FROM Resultat WHERE Code_evenement IN ('..matrice.Evenement_selection..') AND '..colonne..' IS NOT NULL AND LENGTH('..colonne..') > 1 ORDER BY Nom';
	local chaine = '';
	if codes:len() > 0 then
		local tCodes = codes:Split(',');
		for i = 1, #tCodes do
			chaine = chaine..'"'..tCodes[i];
			if i < #tCodes then
				chaine = chaine..'",'
			else
				chaine = chaine..'"';
			end
		end
		cmd = cmd..' AND Code_coureur In('..chaine..')';
	end
	base:TableLoad(tResultat, cmd);
	
	tPropagation = {};
	tCodeCoureur = {};
	local idx = 1;
	local code_lu = nil;
	for i = 0, tResultat:GetNbRows() -1 do
		local code_coureur = tResultat:GetCell('Code_coureur', i);
		local code_evenement = tResultat:GetCellInt('Code_evenement', i);
		local identite = tResultat:GetCell('Nom', i)..' '.. tResultat:GetCell('Prenom', i);
		local valeur = tResultat:GetCell(colonne, i);
		if tCodeCoureur[#tCodeCoureur] == code_coureur then
			idx = idx + 1;
			tPropagation[code_coureur]['Code_evenement'..idx] = code_evenement;
			tPropagation[code_coureur]['Valeur'..idx] = valeur;
			if idx == 5 then
				idx = 1;
			end
		else
			table.insert(tCodeCoureur, code_coureur);
			tPropagation[code_coureur] = {};
			tPropagation[code_coureur].Identite = identite
			tPropagation[code_coureur].Code_evenement1 = code_evenement;
			tPropagation[code_coureur].Code_evenement2 = -1
			tPropagation[code_coureur].Code_evenement3 = -1
			tPropagation[code_coureur].Code_evenement4 = -1
			tPropagation[code_coureur].Code_evenement5 = -1
			tPropagation[code_coureur].Valeur1 = valeur;
			tPropagation[code_coureur].Valeur2 = ''
			tPropagation[code_coureur].Valeur3 = ''
			tPropagation[code_coureur].Valeur4 = ''
			tPropagation[code_coureur].Valeur5 = ''
			idx = 1;
		end
	end
	idx_start = 1;
	AfficheDataPropagation(idx_start);
	
	-- Toolbar 
	local tbpropagation = dlgPropagation:GetWindowName('tbpropagation');
	tbpropagation:AddStretchableSpace();
	local btnValider = tbpropagation:AddTool("Valider", "./res/vpe32x32_save.png");
	tbpropagation:AddSeparator();
	local btnSuite = tbpropagation:AddTool("Suite", "./res/vpe32x32_page_next.png");
	tbpropagation:AddSeparator();
	local btnRetour = tbpropagation:AddTool("Retour", "./res/32x32_exit.png");
	tbpropagation:AddStretchableSpace();
	tbpropagation:Realize();

	dlgPropagation:Bind(eventType.MENU, 
		function(evt) 
			dlgPropagation:EndModal(idButton.CANCEL) 
		end, btnRetour);

	dlgPropagation:Bind(eventType.MENU, 
		function(evt) 
			idx_start = idx_start + 20;
			if tCodeCoureur[idx_start] then
				AfficheDataPropagation(idx_start);
			end
		end, btnSuite);

	dlgPropagation:Bind(eventType.MENU, 
		function(evt)
			if app.GetAuiFrame():MessageBox(
				"Voulez-vous propager le contenu de la colonne "..colonne.." \nà toutes les courses incluses dans la matrice ?", 
				"Attention !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
				) == msgBoxStyle.YES then
				for ligne = 1, 20 do
					if ligne <= #tCodeCoureur then
						local code_coureur =  tCodeCoureur[ligne];
						for idx = 1, 5 do
							if dlgPropagation:GetWindowName('rb'..idx..'_'..ligne):GetValue() == true then
								valeur =  tPropagation[code_coureur]['Valeur'..idx];
								local cmd = 'Update Resultat Set '..colonne..' = "'..valeur..'" Where Code_evenement IN ('..matrice.Evenement_selection..') AND Code_coureur = "'..code_coureur..'"';
								base:Query(cmd);
								
							end
						end
					end
				end
			end
		end
		, btnValider);
				
	dlgPropagation:ShowModal();

end

function AffichedlgCopycolonnes()	-- affiche la boîte de dialogue pour la copie et l'écriture du contenu des colonnes pour toutes les courses de la matrice
	matrice.copySource = nil;
	dlgCopycolonnes = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Copier le contenu des colonnes dans les courses de la matrice', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgCopycolonnes:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'copycolonne', 		-- Facultatif si le node_name est unique ...
		Rows = tCategPresentes:GetNbRows();
	});

	-- Toolbar 
	local tbcopycolonne = dlgCopycolonnes:GetWindowName('tbcopycolonne');
	tbcopycolonne:AddStretchableSpace();
	local btnValider = tbcopycolonne:AddTool("Valider", "./res/vpe32x32_save.png");
	tbcopycolonne:AddSeparator();
	local btnRetour = tbcopycolonne:AddTool("Retour", "./res/32x32_exit.png");
	tbcopycolonne:AddStretchableSpace();
	tbcopycolonne:Realize();

	dlgCopycolonnes:GetWindowName('copycolsource'):Append('');	
	dlgCopycolonnes:GetWindowName('copycolsource'):Append('Groupe');	
	dlgCopycolonnes:GetWindowName('copycolsource'):Append('Equipe');	
	dlgCopycolonnes:GetWindowName('copycolsource'):Append('Critere');	
	dlgCopycolonnes:GetWindowName('copycolsource'):SetSelection(0);

	dlgCopycolonnes:GetWindowName('propagercolsource'):Clear();
	dlgCopycolonnes:GetWindowName('propagercolsource'):Append('');	
	dlgCopycolonnes:GetWindowName('propagercolsource'):Append('Groupe');	
	dlgCopycolonnes:GetWindowName('propagercolsource'):Append('Equipe');	
	dlgCopycolonnes:GetWindowName('propagercolsource'):Append('Critere');	
	dlgCopycolonnes:GetWindowName('propagercolsource'):SetSelection(0);	
	
	dlgCopycolonnes:GetWindowName('copycoldestination'):Append('');	
	dlgCopycolonnes:GetWindowName('copycoldestination'):Append('Groupe');	
	dlgCopycolonnes:GetWindowName('copycoldestination'):Append('Equipe');	
	dlgCopycolonnes:GetWindowName('copycoldestination'):Append('Critere');	
	dlgCopycolonnes:GetWindowName('copycoldestination'):SetSelection(0);	
	dlgCopycolonnes:GetWindowName('destination'):Clear();
	dlgCopycolonnes:GetWindowName('destination'):Append('');	
	dlgCopycolonnes:GetWindowName('destination'):Append('Groupe');	
	dlgCopycolonnes:GetWindowName('destination'):Append('Equipe');	
	dlgCopycolonnes:GetWindowName('destination'):Append('Critere');	
	dlgCopycolonnes:GetWindowName('destination'):SetSelection(0);	
	for i = 1, tCategPresentes:GetNbRows() do
		dlgCopycolonnes:GetWindowName('categ'..i):SetValue(tCategPresentes:GetCell(0, i -1));
	end
	
	-- Bind
	for i = 1, tCategPresentes:GetNbRows() do
		dlgCopycolonnes:Bind(eventType.CHECKBOX, 
			function(evt)
				local mettre = '';
				dlgCopycolonnes:GetWindowName('mettre'):SetValue(mettre);
				for j = 1, tCategPresentes:GetNbRows() do
					if dlgCopycolonnes:GetWindowName('chk'..j):GetValue() == true then
						if mettre:len() == 0 then
							mettre = dlgCopycolonnes:GetWindowName('categ'..j):GetValue();
						else
							mettre = mettre..','..dlgCopycolonnes:GetWindowName('categ'..j):GetValue();
						end
					end
				end
				dlgCopycolonnes:GetWindowName('mettre'):SetValue(mettre);
			end
		,dlgCopycolonnes:GetWindowName('chk'..i));
	end


	dlgCopycolonnes:Bind(eventType.MENU, 
		function(evt)				
			matrice.dialog = dlgCopycolonnes;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgCopycolonnes:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgCopycolonnes();
			matrice.action = 'close';
		end
		, btnValider);
		
	dlgCopycolonnes:Bind(eventType.TEXT, 
		function(evt)
			OnChangeCourseCopycolonnes();
		end
		, dlgCopycolonnes:GetWindowName('copycoursecode'));
	dlgCopycolonnes:Bind(eventType.TEXT, 
		function(evt)
			OnChangeDataCopycolonnes();
		end
		, dlgCopycolonnes:GetWindowName('copydata'));
	dlgCopycolonnes:Bind(eventType.MENU, 
		function(evt) 
			dlgCopycolonnes:EndModal(idButton.CANCEL) 
		end, btnRetour);
	dlgCopycolonnes:ShowModal();
end

function OnSavedlgScriptLua()		-- écriture de la variable scriptLUA à lancer avant les calculs (si l'option est cochée);
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = 'scriptLUA'";
	base:Query(cmd);
	local path1 = dlgScriptLua:GetWindowName('script1'):GetValue();
	matrice.scriptLUA = dlgScriptLua:GetWindowName('script2'):GetValue();
	if string.len(matrice.scriptLUA) > 0 then
		AddRowEvenement_Matrice('scriptLUA', matrice.scriptLUA);
		dlgScriptLua:MessageBox(
				"Enregistrement OK !!!",
				"Script à lancer avant de faire les calculs", 
				msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
				) 
	end
	if string.len(path1) > 0 then
		if dlgScriptLua:MessageBox(
			"Voulez-vous lancer le script "..path1.." ?", 
			"Confirmation !!!",
			msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
			) ~= msgBoxStyle.YES then
				return;
		end
		dofile(path1);
	end
end

function OnPathScriptLua(id)	-- recherche d'un script LUA
	local name = 'à lancer immédiatement';
	local path = {};
	if id == 2 then
		name = 'à lancer avant de faire les calculs';
	end
	local fileDialog = wnd.CreateFileDialog(dlgScriptLua,
		"Sélection du script LUA "..name,
		app.GetPath(), 
		"",
		"*.lua|*.lua",
		fileDialogStyle.OPEN+fileDialogStyle.FD_FILE_MUST_EXIST
	);
	if fileDialog:ShowModal() == idButton.OK then
		path[id] = string.gsub(fileDialog:GetPath(), app.GetPathSeparator(), "/");
		dlgScriptLua:GetWindowName('script'..id):SetValue(path[id]);
		if id == 2 then
			matrice.scriptLUA = path[id];
		end
	else
		dlgScriptLua:GetWindowName('script'..id):SetValue('');		
		if id == 2 then
			matrice.scriptLUA = nil;
		end
	end
end

function AffichedlgScriptLua()	-- affiche la boîte de dialogue de recherche d'un script LUA
	matrice.copySource = nil;
	dlgScriptLua = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Rechercher un script LUA', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgScriptLua:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'scriptlua' 		-- Facultatif si le node_name est unique ...
	});
	
	-- Toolbar 
	local tbscriptlua = dlgScriptLua:GetWindowName('tbscriptlua');
	tbscriptlua:AddStretchableSpace();
	local btnValider = tbscriptlua:AddTool("Valider", "./res/vpe32x32_save.png");
	tbscriptlua:AddSeparator();
	local btnRAZ = tbscriptlua:AddTool("Effacer", "./res/32x32_clear.png");
	tbscriptlua:AddSeparator();
	local btnRetour = tbscriptlua:AddTool("Retour", "./res/32x32_exit.png");
	tbscriptlua:AddStretchableSpace();
	tbscriptlua:Realize();
	
	if matrice.scriptLUA then
		dlgScriptLua:GetWindowName('script2'):SetValue(matrice.scriptLUA);
	end
	-- Bind
	dlgScriptLua:Bind(eventType.MENU, 
		function(evt)
			TimerStart(dlgScriptLua)
			OnSavedlgScriptLua();
		end
		, btnValider);
	dlgScriptLua:Bind(eventType.MENU, 
		function(evt)
			dlgScriptLua:GetWindowName('script2'):SetValue('');
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = 'scriptLUA'";
			base:Query(cmd);
			matrice.scriptLUA = nil;
			dlgScriptLua:MessageBox(
					"Le script LUA a été effacé !!",
					"Script à lancer avant de faire les calculs", 
					msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
					) 
			dlgScriptLua:EndModal(idButton.OK)
		end
		, btnRAZ);
	for i = 1, 2 do
		dlgScriptLua:Bind(eventType.BUTTON, function(evt) OnPathScriptLua(i) end, dlgScriptLua:GetWindowName('bscript'..i));
	end
		
	dlgScriptLua:Bind(eventType.MENU, function(evt) dlgScriptLua:EndModal(idButton.CANCEL) end, btnRetour);
	dlgScriptLua:ShowModal();
end

function OnSavedlgInscription()		-- lecture et écriture des variables pour la création d'une nouvelle course.
	matrice.inscriptionPresent = dlgInscription:GetWindowName('presents'):GetValue();
	matrice.garderDossards = dlgInscription:GetWindowName('garderdossards'):GetValue();
	matrice.typeTirage = dlgInscription:GetWindowName('typetirage'):GetValue();
	matrice.bibo = tonumber(dlgInscription:GetWindowName('bibo'):GetValue()) or 0;
	if string.find(matrice.typeTirage, 'bibo') and matrice.bibo == 0 then
		dlgInscription:MessageBox(
				"Vous devez indiquer la valeur du bibo\npour générer le fichier inscription.",
				"Saisie du bibo", 
				msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
				) 
		return;
	end
	dlgInscription:EndModal(idButton.CANCEL)
	matrice.panel_name = 'nada';
	Calculer(nil);
end

function AffichedlgInscription()	-- boîte de dialogue pour la création d'une nouvelle course.
	dlgInscription = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Générer un fichier Inscription', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgInscription:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'inscription' 		-- Facultatif si le node_name est unique ...
	});

	-- Toolbar 
	local tbinscription = dlgInscription:GetWindowName('tbinscription');
	tbinscription:AddStretchableSpace();
	local btnValider = tbinscription:AddTool("Valider", "./res/vpe32x32_save.png");
	tbinscription:AddSeparator();
	local btnRetour = tbinscription:AddTool("Retour", "./res/32x32_exit.png");
	tbinscription:AddStretchableSpace();
	tbinscription:Realize();
	
	-- variables
	dlgInscription:GetWindowName('typetirage'):Clear();
	dlgInscription:GetWindowName('typetirage'):Append('1.Global à la mêlée');
	dlgInscription:GetWindowName('typetirage'):Append("2.Selon le classement du Challenge");
	dlgInscription:GetWindowName('typetirage'):Append("3.Selon le classement du Challenge ET inversion des x meilleurs");
	dlgInscription:GetWindowName('typetirage'):Append("4.Selon le classement du Challenge ET tirage au sort des x meilleurs");
	dlgInscription:GetWindowName('typetirage'):Append("5.Selon les points inscription ET tirage au sort des x meilleurs");
	dlgInscription:GetWindowName('typetirage'):SetSelection(0);
	dlgInscription:GetWindowName('inscriptionapres'):Clear();
	dlgInscription:GetWindowName('inscriptionapres'):Append('');
	dlgInscription:GetWindowName('inscriptionapres'):SetSelection(0);
	dlgInscription:GetWindowName('garderdossards'):Enable(false)
	dlgInscription:GetWindowName('inscriptionapres'):Enable(false)
	dlgInscription:GetWindowName('bibo'):Enable(false)
	
	-- Bind
	dlgInscription:Bind(eventType.CHECKBOX, 
		function(evt) 
			dlgInscription:GetWindowName('garderdossards'):Enable(dlgInscription:GetWindowName('presents'):GetValue())
			dlgInscription:GetWindowName('inscriptionapres'):Enable(dlgInscription:GetWindowName('presents'):GetValue())
			if dlgInscription:GetWindowName('presents'):GetValue() == true then
				dlgInscription:GetWindowName('typetirage'):Clear();
				dlgInscription:GetWindowName('typetirage'):Append('1.Global à la mêlée');
				dlgInscription:GetWindowName('typetirage'):Append("2.Selon le classement du Challenge");
				dlgInscription:GetWindowName('typetirage'):Append("3.Selon le classement du Challenge ET inversion des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):Append("4.Selon le classement du Challenge ET tirage au sort des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):Append("5.Selon les points inscription ET tirage au sort des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):Append("6.Conserver l'ordre des dossards");
				dlgInscription:GetWindowName('typetirage'):Append("7.Inverser l'ordre des dossards");
				dlgInscription:GetWindowName('typetirage'):SetSelection(0);
				dlgInscription:GetWindowName('inscriptionapres'):Clear();
				dlgInscription:GetWindowName('inscriptionapres'):Append('');
				LitMatriceCourses(false);
				local last = tMatrice_Courses:GetNbRows() -1;
				local txt = 'n° '..tMatrice_Courses:GetCell('Code', last)..' - '..tMatrice_Courses:GetCell('Date_epreuve', last)..' - '..tMatrice_Courses:GetCell('Station', last)..' : '..tMatrice_Courses:GetCell('Code_discipline', last);
				dlgInscription:GetWindowName('inscriptionapres'):SetValue(txt);
			else
				dlgInscription:GetWindowName('typetirage'):Clear();
				dlgInscription:GetWindowName('typetirage'):Append('1.Global à la mêlée');
				dlgInscription:GetWindowName('typetirage'):Append("2.Selon le classement du Challenge");
				dlgInscription:GetWindowName('typetirage'):Append("3.Selon le classement du Challenge ET inversion des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):Append("4.Selon le classement du Challenge ET tirage au sort des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):Append("5.Selon les points inscription ET tirage au sort des x meilleurs");
				dlgInscription:GetWindowName('typetirage'):SetSelection(0);
				dlgInscription:GetWindowName('inscriptionapres'):SetValue('');
			end
		end,
		dlgInscription:GetWindowName('presents'));
	dlgInscription:Bind(eventType.COMBOBOX, 
		function(evt) 
			if string.find(dlgInscription:GetWindowName('typetirage'):GetValue(), 'tirage') then
				dlgInscription:GetWindowName('bibo'):Enable(true);
			else
				dlgInscription:GetWindowName('bibo'):SetValue('');
				dlgInscription:GetWindowName('bibo'):Enable(false);
			end
		end,
		dlgInscription:GetWindowName('typetirage'));

	dlgInscription:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgAnalyse;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgAnalyse:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgInscription() 
			matrice.action = 'close';
		end, btnValider);
	dlgInscription:Bind(eventType.MENU, 
		function(evt) 
			dlgInscription:EndModal(idButton.CANCEL) 
		end, btnRetour);
	dlgInscription:ShowModal();
end

function BuildRegroupement()
	local cmd = "Select * From Regroupement Where Code_saison = '"..matrice.Saison.."'";
	if matrice.comboActivite then
		cmd = cmd.." And Code_activite = '"..matrice.comboActivite.."'";
	end
	if matrice.comboEntite then
		cmd = cmd.." And Code_entite = '"..matrice.comboEntite.."'";
	end
	cmd = cmd.." Order By Ordre";
	base:TableLoad(tRegroupement, cmd);
end

function OnSavedlgFiltrePoint(raz)
	matrice.combListe0Entite = nil; matrice.comboListe0Classement = nil; matrice.comboListe0 = nil;
	matrice.numPtsBas = nil; matrice.numPtsHaut = nil;
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle In('comboListe0Entite', 'comboListe0Classement', 'comboListe0', 'numPtsBas', 'numPtsHaut', 'comboRecalculFiltrePoints')";
	base:Query(cmd);
	if raz == false then
		matrice.comboListe0Classement = dlgFiltrePoint:GetWindowName('comboListe0Classement'):GetValue();
		matrice.comboListe0 = dlgFiltrePoint:GetWindowName('comboListe0'):GetValue();
		matrice.numPtsBas = tonumber(dlgFiltrePoint:GetWindowName('numPtsBas'):GetValue()) or 0;
		matrice.numPtsHaut = tonumber(dlgFiltrePoint:GetWindowName('numPtsHaut'):GetValue()) or 0;
		matrice.comboRecalculFiltrePoints = dlgFiltrePoint:GetWindowName('comboRecalculFiltrePoints'):GetValue();
		AddRowEvenement_Matrice('comboListe0Classement', matrice.comboListe0Classement);
		AddRowEvenement_Matrice('comboListe0', matrice.comboListe0 );
		AddRowEvenement_Matrice('numPtsBas', matrice.numPtsBas);
		AddRowEvenement_Matrice('numPtsHaut', matrice.numPtsHaut);
		AddRowEvenement_Matrice('comboRecalculFiltrePoints', matrice.comboRecalculFiltrePoints);
	end
end

function AffichedlgVisuFiltrexPoints()		-- boîte de dialogue de filtrage des coureurs par les points. S'il existe ,
	dlgFiltrePoint = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Plage de points - Sélection des coureurs', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgFiltrePoint:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'configplagepoints' 		-- Facultatif si le node_name est unique ...
	});

	dlgFiltrePoint:GetWindowName('comboRecalculFiltrePoints'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgFiltrePoint:GetWindowName('comboRecalculFiltrePoints'):SetValue(matrice.comboRecalculFiltrePoints);
	-- Toolbar 
	local tbconfigplagepoints = dlgFiltrePoint:GetWindowName('tbconfigplagepoints');
	tbconfigplagepoints:AddStretchableSpace();
	local btnSaveEdit = tbconfigplagepoints:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbconfigplagepoints:AddSeparator();
	local btnRAZ = tbconfigplagepoints:AddTool("RAZ du filtre", "./res/32x32_clear.png");
	tbconfigplagepoints:AddSeparator();
	local btnClose = tbconfigplagepoints:AddTool("Retour", "./res/32x32_exit.png");
	tbconfigplagepoints:AddStretchableSpace();

	tbconfigplagepoints:Realize();
	-- Initialisation des controles et affectation des variables
	dlgFiltrePoint:GetWindowName('comboListe0Entite'):Append('FFS');
	dlgFiltrePoint:GetWindowName('comboListe0Entite'):Append('FIS');
	if matrice.combListe0Entite then
		dlgFiltrePoint:GetWindowName('comboListe0Entite'):SetValue(matrice.combListe0Entite);
		PopulateComboClassementEtListe('dlgFiltrePoint', 0);
	end
	if matrice.comboListe0Classement then
		dlgFiltrePoint:GetWindowName('comboListe0Classement'):SetValue(matrice.comboListe0Classement);
	end
	if matrice.comboListe0 then
		dlgFiltrePoint:GetWindowName('comboListe0'):SetValue(matrice.comboListe0);
	end
	dlgFiltrePoint:GetWindowName('numPtsBas'):SetValue(matrice.numPtsBas);
	dlgFiltrePoint:GetWindowName('numPtsHaut'):SetValue(matrice.numPtsHaut);
	-- dlgFiltrePoint:Refresh();

	-- Bind
	dlgFiltrePoint:Bind(eventType.COMBOBOX, 
		function(evt) 
			OnChangecomboClassement();
		end,  
		dlgFiltrePoint:GetWindowName('comboListe0Classement'));
	dlgFiltrePoint:Bind(eventType.COMBOBOX, 
		function(evt) 
			PopulateComboClassementEtListe('dlgFiltrePoint', 0);
		end,  
		dlgFiltrePoint:GetWindowName('comboListe0Entite'));
	tbconfigplagepoints:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgFiltrePoint;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgFiltrePoint:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgFiltrePoint(false);
			matrice.action = 'close';
		end, btnSaveEdit);
	tbconfigplagepoints:Bind(eventType.MENU, 
			function(evt) 
				OnSavedlgFiltrePoint(true);
				dlgFiltrePoint:EndModal(idButton.OK)
			end, btnRAZ);
	tbconfigplagepoints:Bind(eventType.MENU, 
			function(evt) 
				dlgFiltrePoint:EndModal(idButton.CANCEL)
			end, btnClose);
	dlgFiltrePoint:ShowModal();
end

function PopulateComboClassementEtListe(dlg, idx)	-- fonction commune pour AffichedlgColonne et AffichedlgVisuFiltrexPoints
	local dialog = nil;
	local comboliste = nil;
	local matricecomboclassement = nil;
	local matricecomboentite = nil;
	
	matrice['comboListe'..idx..'Entite'] = matrice['comboListe'..idx..'Entite'] or matrice.comboEntite;
	local comboclassement = 'comboListe'..idx..'Classement';
	comboliste = 'comboListe'..idx;
	if dlg == 'dlgColonne' then
		dialog = dlgColonne;
		if idx == 1 then
			if not matrice.comboListe1Entite then
				matrice.comboListe1Entite = matrice.comboEntite;
			end
			matricecomboentite = matrice.comboListe1Entite;
			if matrice.comboListe1Classement then
				matricecomboclassement = matrice.comboListe1Classement;
			end
			if matrice.comboListe1 then
				matricecomboliste = matrice.comboListe1;
			end
			dlgColonne:GetWindowName('comboListe1Entite'):Enable(dialog:GetWindowName('chk12'):GetValue() == true);
			dlgColonne:GetWindowName('comboListe1Classement'):Enable(dialog:GetWindowName('chk12'):GetValue() == true);
			dlgColonne:GetWindowName('comboListe1'):Enable(dialog:GetWindowName('chk12'):GetValue() == true);
		else
			if not matrice.comboListe2Entite then
				matrice.comboListe2Entite = matrice.comboEntite;
			end
			matricecomboentite = matrice.comboListe2Entite;
			if matrice.comboListe2Classement then
				matricecomboclassement = matrice.comboListe2Classement;
			end
			if matrice.comboListe2 then
				matricecomboliste = matrice.comboListe2;
			end
			dlgColonne:GetWindowName('comboListe2Entite'):Enable(false);
			dlgColonne:GetWindowName(comboclassement):Enable(dialog:GetWindowName('chk13'):GetValue() == true);
			dlgColonne:GetWindowName(comboliste):Enable(dialog:GetWindowName('chk13'):GetValue() == true);
		end
	elseif dlg == 'dlgFiltrePoint' then
		dialog = dlgFiltrePoint;
		matrice.combListe0Entite = matrice.combListe0Entite or matrice.comboEntite;
		matricecomboentite = dialog:GetWindowName('comboListe0Entite'):GetValue();
		matrice.combListe0Entite = matricecomboentite;
	end
	local cmd = '';
	if matrice.comboActivite == "ALP" then
		if matricecomboentite == "FFS" then
			cmd = "Select * From Type_Classement Where Code_activite = '"..matrice.comboActivite.."' And Code In ('FAU') And Affichage = 'O' Order By Libelle DESC";
		else
			cmd = "Select * From Type_Classement Where Code_activite = '"..matrice.comboActivite.."' And Code In ('IASL', 'IAGS', 'IASG', 'IADH') And Affichage = 'O' Order By Libelle DESC";
		end
	else
	end
	base:TableLoad(tType_Classement, cmd);
	if matrice.debug == true then
		adv.Alert("PopulateComboClassementEtListe - Snapshot('Type_Classement.db3')");
		tType_Classement:Snapshot('Type_Classement.db3');
	end
	dialog:GetWindowName(comboclassement):Clear();
	for i = 0, tType_Classement:GetNbRows()-1 do
		dialog:GetWindowName(comboclassement):Append(tType_Classement:GetCell('Libelle', i));
	end
	if matrice.comboEntite == 'FIS' then
		dialog:GetWindowName(comboclassement):Append('les meilleurs points');
	end
	if matricecomboclassement then
		local r = tType_Classement:GetIndexRow('Code', matricecomboclassement);
		if r >= 0 then
			dialog:GetWindowName(comboclassement):SetValue(tType_Classement:GetCell('Libelle', r));
		end
	else
		dialog:GetWindowName(comboclassement):SetSelection(0);
		matricecomboclassement = dialog:GetWindowName(comboclassement):GetValue();
	end
	-- pour les comboListex
	dialog:GetWindowName(comboliste):Clear();
	local typeclassement = '';
	if matrice.comboActivite == 'ALP' then
		if matricecomboentite == "FIS" then
			-- adv.Alert('FIS tListe:GetNbRows() = '..tListe:GetNbRows());
			typeclassement = 'IAU';
			dialog:GetWindowName('comboListe'..idx):Clear();
			matrice['comboListe'..idx] = matrice['comboListe'..idx] or 0;
			for i = 0, tListe:GetNbRows() -1 do
				dialog:GetWindowName('comboListe'..idx):Append(tListe:GetCell('Code_liste', i));
			end
			dialog:GetWindowName('comboListe'..idx):SetSelection(matrice['comboListe'..idx]);
		else
			typeclassement = 'FAU';
			dialog:GetWindowName('comboListe'..idx):Clear();
			matrice['comboListe'..idx] = matrice['comboListe'..idx] or 0;
			for i = 0, tListe:GetNbRows() -1 do
				dialog:GetWindowName('comboListe'..idx):Append(tListe:GetCell('Code_liste', i));
			end
			dialog:GetWindowName('comboListe'..idx):SetSelection(matrice['comboListe'..idx]);
		end
	else
	end
end

function OnSavedlgTexte()
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle Like 'texte%')";
	base:Query(cmd);
	matrice.texteImprimerHeader = dlgTexte:GetWindowName('texteImprimerHeader'):GetValue();
	matrice.texteMargeHaute1 = dlgTexte:GetWindowName('texteMargeHaute1'):GetValue();
	matrice.texteMargeHaute2 = dlgTexte:GetWindowName('texteMargeHaute2'):GetValue();
	matrice.texteImprimerClubLong = dlgTexte:GetWindowName('texteImprimerClubLong'):GetValue();
	matrice.texteImprimerLayer = dlgTexte:GetWindowName('texteImprimerLayer'):GetValue();
	matrice.texteImprimerLayerPage = dlgTexte:GetWindowName('texteImprimerLayerPage'):GetValue();
	matrice.texteFontSize = dlgTexte:GetWindowName('texteFontSize'):GetValue();
	matrice.texteLargeurLarge = dlgTexte:GetWindowName('texteLargeurLarge'):GetValue();
	matrice.texteLargeurEtroite = dlgTexte:GetWindowName('texteLargeurEtroite'):GetValue();
	matrice.texteImprimerDeparts = dlgTexte:GetWindowName('texteImprimerDeparts'):GetValue();
	matrice.texteImprimerEtapes = dlgTexte:GetWindowName('texteImprimerEtapes'):GetValue();
	matrice.texteImprimerPourcentage = dlgTexte:GetWindowName('texteImprimerPourcentage'):GetValue();
	matrice.texteImprimerStatCourses = dlgTexte:GetWindowName('texteImprimerStatCourses'):GetValue();
	matrice.texteLigne2Texte = dlgTexte:GetWindowName('texteLigne2Texte'):GetValue();
	matrice.texteImageStatCourses = dlgTexte:GetWindowName('texteImageStatCourses'):GetValue();
	matrice.texteCodeComplet = dlgTexte:GetWindowName('texteCodeComplet'):GetValue();
	matrice.texteFiltreSupplementaire = dlgTexte:GetWindowName('texteFiltreSupplementaire'):GetValue();
	matrice.texteNbColPresCourses = dlgTexte:GetWindowName('texteNbColPresCourses'):GetValue();
	matrice.texteComiteOrigine = dlgTexte:GetWindowName('texteComiteOrigine'):GetValue();
	matrice.texteCodex = dlgTexte:GetWindowName('texteCodex'):GetValue();
	AddRowEvenement_Matrice('texteImprimerHeader', matrice.texteImprimerHeader);
	AddRowEvenement_Matrice('texteMargeHaute1', matrice.texteMargeHaute1);
	AddRowEvenement_Matrice('texteMargeHaute2', matrice.texteMargeHaute1);
	AddRowEvenement_Matrice('texteImprimerClubLong', matrice.texteImprimerClubLong);
	AddRowEvenement_Matrice('texteFontSize', matrice.texteFontSize);
	AddRowEvenement_Matrice('texteImprimerLayer', matrice.texteImprimerLayer);
	AddRowEvenement_Matrice('texteImprimerLayerPage', matrice.texteImprimerLayerPage);
	AddRowEvenement_Matrice('texteLargeurLarge', matrice.texteLargeurLarge);
	AddRowEvenement_Matrice('texteLargeurEtroite', matrice.texteLargeurEtroite);
	AddRowEvenement_Matrice('texteImprimerDeparts', matrice.texteImprimerDeparts);
	AddRowEvenement_Matrice('texteImprimerEtapes', matrice.texteImprimerEtapes);
	AddRowEvenement_Matrice('texteImprimerPourcentage', matrice.texteImprimerPourcentage);
	AddRowEvenement_Matrice('texteImprimerStatCourses', matrice.texteImprimerStatCourses);
	AddRowEvenement_Matrice('texteNbColPresCourses', matrice.texteNbColPresCourses);
	AddRowEvenement_Matrice('texteComiteOrigine', matrice.texteComiteOrigine);
	AddRowEvenement_Matrice('texteLigne2Texte', matrice.texteLigne2Texte);
	AddRowEvenement_Matrice('texteImageStatCourses', matrice.texteImageStatCourses);
	AddRowEvenement_Matrice('texteCodeComplet', matrice.texteCodeComplet);
	AddRowEvenement_Matrice('texteCodex', matrice.texteCodex);
	AddRowEvenement_Matrice('texteFiltreSupplementaire', matrice.texteFiltreSupplementaire);
end

function LectureLayers(node)
	if node == nil then
		return
	end
	child = xmlNode.GetChildren(node);
	while child ~= nil do
		if node:HasAttribute("id") then 		-- on est sur un node = layer
			table.insert(matrice.layers, node:GetAttribute("id"));
		end
		LectureLayers(child);
	end
	LectureLayers(node:GetNext())
end

function AffichedlgTexte()		-- boîte de dialogue pour le choix des textes à imprimer 
	dlgTexte = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Paramétrage complémentaire de la matrice', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgTexte:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'texte' 				-- Facultatif si le node_name est unique ...
	});
	
	matrice.layers = {};
	local xml_layers = './edition/layer.perso.xml';
	if app.FileExists(xml_layers) then
		local doc = xmlDocument.Create(xml_layers);
		local root = doc:GetRoot();
		if root ~= nil then
			LectureLayers(root);
		end
		doc:Delete();
	else
		local utf8 = true;
		local doc = xmlDocument.Create();
		local nodeRoot = xmlNode.Create(nil, xmlNodeType.ELEMENT_NODE, "layers");
		if doc:SetRoot(nodeRoot) == false then
			-- adv.Alert('doc:SetRoot(nodeRoot) == false');
			return;
		end
		doc:SaveFile(app.GetPath()..'/edition/layer.perso.xml');
		doc:Delete();
	end
	-- Toolbar 
	local tbtexte = dlgTexte:GetWindowName('tbtexte');
	tbtexte:AddStretchableSpace();
	local btnSaveEdit = tbtexte:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbtexte:AddSeparator();
	local btnClose = tbtexte:AddTool("Retour", "./res/32x32_exit.png");
	tbtexte:AddStretchableSpace();

	tbtexte:Realize();

	-- Initialisation des controles et affectation des variables
	
	dlgTexte:GetWindowName('texteImprimerHeader'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerHeader'):SetValue(matrice.texteImprimerHeader);
	dlgTexte:GetWindowName('texteMargeHaute1'):SetValue(matrice.texteMargeHaute1);
	dlgTexte:GetWindowName('texteMargeHaute2'):SetValue(matrice.texteMargeHaute2);
	dlgTexte:GetWindowName('texteImprimerClubLong'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerClubLong'):SetValue(matrice.texteImprimerClubLong);
	dlgTexte:GetWindowName('texteFiltreSupplementaire'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteFiltreSupplementaire'):SetValue(matrice.texteFiltreSupplementaire);
	
	dlgTexte:GetWindowName('texteNbColPresCourses'):Clear();
	dlgTexte:GetWindowName('texteNbColPresCourses'):Append('3');
	dlgTexte:GetWindowName('texteNbColPresCourses'):Append('4');
	dlgTexte:GetWindowName('texteNbColPresCourses'):Append('5');
	dlgTexte:GetWindowName('texteNbColPresCourses'):SetValue(matrice.texteNbColPresCourses);
	dlgTexte:GetWindowName('texteComiteOrigine'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteComiteOrigine'):SetValue(matrice.texteComiteOrigine);

	dlgTexte:GetWindowName('texteFontSize'):SetValue(matrice.texteFontSize);
	dlgTexte:GetWindowName('texteImprimerLayer'):Clear();
	dlgTexte:GetWindowName('texteImprimerLayer'):Append('');
	dlgTexte:GetWindowName('texteImprimerLayerPage'):Clear();
	dlgTexte:GetWindowName('texteImprimerLayerPage'):Append('Toutes les pages');
	dlgTexte:GetWindowName('texteImprimerLayerPage'):Append('Sur la page 1');
	dlgTexte:GetWindowName('texteImprimerLayerPage'):Append('Sur la page 2 et suivante');
	dlgTexte:GetWindowName('texteImprimerStatCourses'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerStatCourses'):SetValue(matrice.texteImprimerStatCourses);
	dlgTexte:GetWindowName('texteLigne2Texte'):SetValue(matrice.texteLigne2Texte);
	dlgTexte:GetWindowName('texteImageStatCourses'):SetValue(matrice.texteImageStatCourses);
	
	for i = 1, #matrice.layers do
		dlgTexte:GetWindowName('texteImprimerLayer'):Append(matrice.layers[i]);
	end
	dlgTexte:GetWindowName('texteImprimerLayer'):SetValue(matrice.texteImprimerLayer);
	dlgTexte:GetWindowName('texteImprimerLayerPage'):SetValue(matrice.texteImprimerLayerPage);
	local array = {'0,5','0,6','0,7','0,8', '0,9', '1', '1,1', '1,2', '1,3', '1,4', '1,5'};
	dlgTexte:GetWindowName('texteLargeurEtroite'):Clear();
	dlgTexte:GetWindowName('texteLargeurLarge'):Clear();
	for i = 1, #array do
		dlgTexte:GetWindowName('texteLargeurLarge'):Append(tostring(array[i]));
		dlgTexte:GetWindowName('texteLargeurEtroite'):Append(tostring(array[i]));
	end
	dlgTexte:GetWindowName('texteLargeurEtroite'):SetValue(matrice.texteLargeurEtroite);
	dlgTexte:GetWindowName('texteLargeurLarge'):SetValue(matrice.texteLargeurLarge);
	
	dlgTexte:GetWindowName('texteImprimerDeparts'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerDeparts'):SetValue(matrice.texteImprimerDeparts);
	dlgTexte:GetWindowName('texteImprimerEtapes'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerEtapes'):SetValue(matrice.texteImprimerEtapes);
	dlgTexte:GetWindowName('texteImprimerPourcentage'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteImprimerPourcentage'):SetValue(matrice.texteImprimerPourcentage);

	dlgTexte:GetWindowName('texteCodeComplet'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteCodeComplet'):SetValue(matrice.texteCodeComplet);

	dlgTexte:GetWindowName('texteCodex'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgTexte:GetWindowName('texteCodex'):SetValue(matrice.texteCodex);

	-- Bind
	tbtexte:Bind(eventType.MENU, 
		function(evt) 
			if matrice.bloc2 == true and dlgTexte:GetWindowName('texteImprimerStatCourses'):GetValue() == 'Oui' then
				dlgConfig:MessageBox(
					"L'impression des du tableau des critères de calcul est incompatible\navec l'existence d'un bloc 2.",
					"Merci de saisir une course", 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					) ;
				dlgTexte:GetWindowName('texteImprimerStatCourses'):SetValue('Non');
			end
			matrice.dialog = dlgTexte;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			-- dlgTexte:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgTexte();
			matrice.action = 'close';
		end, 
		btnSaveEdit);
		
	dlgTexte:Bind(eventType.BUTTON, 
		function(evt) 
			local returnPath = "";
			local fileDialog = wnd.CreateFileDialog(dlgTexte,
				"Sélection du fichier image des critères de calcul",
				app.GetPath()..app.GetPathSeparator()..'logo', 
				filename,
				"*.jpg, *.gif, *.png|*.jpg;*.gif;*.png", fileDialogStyle.OPEN);
			if fileDialog:ShowModal() == idButton.OK then
				matrice.texteImageStatCourses = string.gsub(fileDialog:GetPath(), '\\', '/');
			else
				matrice.texteImageStatCourses = '';
			end
				dlgTexte:GetWindowName('texteImageStatCourses'):SetValue(matrice.texteImageStatCourses);
		end, 
		dlgTexte:GetWindowName('pathimagestat'));
	dlgTexte:Bind(eventType.COMBOBOX, 
		function(evt) 
			dlgTexte:GetWindowName('texteLigne2Texte'):Enable(dlgTexte:GetWindowName('texteImprimerStatCourses'):GetValue() == 'Oui');
		end, 
		dlgTexte:GetWindowName('texteImprimerStatCourses'));
	tbtexte:Bind(eventType.MENU, function(evt) dlgTexte:EndModal(idButton.CANCEL) end, btnClose);
	dlgTexte:ShowModal();
end

function OnSavedlgAnalyse()
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like 'analyseGauche%'";
	base:Query(cmd);
	local etou = nil;
	local valeur = '';
	local ecrire = false;
	local arlignes = {};
	local idxcritere = 0;
	for i = 1, 10 do
		local gfaire = tonumber(dlgAnalyse:GetWindowName('gfaire'..i):GetValue()) or 0;
		local gxpremiers = tonumber(dlgAnalyse:GetWindowName('gxpremiers'..i):GetValue()) or 0;
		local discipline = dlgAnalyse:GetWindowName('discipline'..i):GetValue();
		if i == 1 then
			valeur = gfaire..','..gxpremiers..','..discipline;
		else
			etou = dlgAnalyse:GetWindowName('etou'..i):GetValue();
			if etou:len() == 0 or i == 10 then
				if valeur:len() > 0 then
					idxcritere = idxcritere + 1;
					AddRowEvenement_Matrice('analyseGauche'..idxcritere, valeur);
					matrice['analyseGauche'..idxcritere] = valeur;
					valeur = '';
				end
			elseif etou:In('ET','OU') then
				valeur = valeur..etou..gfaire..','..gxpremiers..','..discipline;
			elseif etou == '+' then
				idxcritere = idxcritere + 1;
				AddRowEvenement_Matrice('analyseGauche'..idxcritere, valeur);
				matrice['analyseGauche'..idxcritere] = valeur;
				valeur = gfaire..','..gxpremiers..','..discipline;
			end
		end
	end
	matrice.analyseGaucheListe = dlgAnalyse:GetWindowName('analyseGaucheListe'):GetValue();
	AddRowEvenement_Matrice('analyseGaucheListe', matrice.analyseGaucheListe);
	matrice.analyseGaucheDiscipline = dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):GetValue();
	AddRowEvenement_Matrice('analyseGaucheDiscipline', matrice.analyseGaucheDiscipline);
	matrice.lignegauche = 0;
	-- AddRowEvenement_Matrice('analyseGaucheClassement', matrice.analyseGaucheClassement);
end

function SetAnalyseGauche(param, etou)
	-- un sous-critère peut être de la forme :
	-- avant SetAnalyseGauche , matrice['analyseGauche'..1] = 3,5,*, etou = nil	
	-- avant SetAnalyseGauche , matrice['analyseGauche'..2] = 2,10,SLOU2,10,GS, etou = OU	
	-- avant SetAnalyseGauche , matrice['analyseGauche'..3] = 1,20,SLET1,20,GSET1,20,SG, etou = ET	
	if etou then
		local arChaine = param:Split(etou);		-- 2,10,SLOU2,10,GS
		for i = 1, #arChaine do
			matrice.lignegauche = matrice.lignegauche + 1;
			local t = arChaine[i]:Split(',');
			for j = 1, #t do
				dlgAnalyse:GetWindowName('gfaire'..matrice.lignegauche):SetValue(t[1]);
				dlgAnalyse:GetWindowName('gxpremiers'..matrice.lignegauche):SetValue(t[2]);
				dlgAnalyse:GetWindowName('discipline'..matrice.lignegauche):SetValue(t[3]);
			end
			if i > 1 then
				dlgAnalyse:GetWindowName('etou'..matrice.lignegauche):SetValue(etou);
			end
		end
	else
		matrice.lignegauche = matrice.lignegauche + 1;
		local t = param:Split(',');
		dlgAnalyse:GetWindowName('gfaire'..matrice.lignegauche):SetValue(t[1]);
		dlgAnalyse:GetWindowName('gxpremiers'..matrice.lignegauche):SetValue(t[2]);
		dlgAnalyse:GetWindowName('discipline'..matrice.lignegauche):SetValue(t[3]);
		if dlgAnalyse:GetWindowName('etou'..matrice.lignegauche) then
			dlgAnalyse:GetWindowName('etou'..matrice.lignegauche):SetValue('+');
		end
	end
end

function AffichedlgAnalyse()	
	local txt = 'Les points de la liste choisie seront imprimés pour information. \nEn technique ou vitesse, le choix se fait sur le meilleur classement mondial.';
	dlgAnalyse = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Analyse des performances', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgAnalyse:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'analyse', 			-- Facultatif si le node_name est unique ...
		txt_label = txt,
		params = {Activite = matrice.comboActivite, Saison = matrice.Saison}
	});

	-- Toolbar 
	local tbanalyse = dlgAnalyse:GetWindowName('tbanalyse');
	tbanalyse:AddStretchableSpace();
	local btnSaveEdit = tbanalyse:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbanalyse:AddSeparator();
	local btnRAZ = tbanalyse:AddTool("Tout effacer", "./res/vpe32x32_save.png");
	tbanalyse:AddSeparator();
	local btnClose = tbanalyse:AddTool("Retour", "./res/32x32_exit.png");
	tbanalyse:Bind(eventType.MENU, function(evt) dlgAnalyse:EndModal(idButton.CANCEL) end, btnClose);
	tbanalyse:AddStretchableSpace();

	tbanalyse:Realize();

	dlgAnalyse:GetWindowName('analyseGaucheListe'):SetTable(tListe, 'Code_liste', 'Code_liste');
	dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):Clear();
	if matrice.comboEntite == 'FIS' then
		for row = 0, tDiscipline:GetNbRows() -1 do
			dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):Append(tDiscipline:GetCell('Code', row));
		end
		dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):Append('vitesse');
		dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):Append('technique');
	else
		dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):Append('Toutes disciplines');
	end	

	-- Initialisation des controles et affectation des variables
	dlgAnalyse:GetWindowName('analyseGaucheListe'):SetValue(matrice.analyseGaucheListe);
	dlgAnalyse:GetWindowName('analyseGaucheDiscipline'):SetValue(matrice.analyseGaucheDiscipline);
	-- 1,10,SLET1,10,GS : il faut avoir fait 1 fois dans les 10 en SL et 1 fois dans les 10 en GS, les 2 sous critères doivent être satisfaits
	-- Ex f = 3,5,* 			-> on remplit la ligne 1
	--    analyseGauche2 = 1,10,SLOU1,10,GS	-> on remplit les lignes 2 et 3	

	for i = 1, 10 do
		if i > 1 then
			dlgAnalyse:GetWindowName('etou'..i):Clear();
			dlgAnalyse:GetWindowName('etou'..i):Append('');
			dlgAnalyse:GetWindowName('etou'..i):Append('+');
			dlgAnalyse:GetWindowName('etou'..i):Append('ET');
			dlgAnalyse:GetWindowName('etou'..i):Append('OU');
		end
		dlgAnalyse:GetWindowName('discipline'..i):Clear();
		for row = 0, tDiscipline:GetNbRows() -1 do
			dlgAnalyse:GetWindowName('discipline'..i):Append(tDiscipline:GetCell('Code', row));
		end
		if matrice.comboEntite == 'FIS' then
			dlgAnalyse:GetWindowName('discipline'..i):Append('Vitesse');
			dlgAnalyse:GetWindowName('discipline'..i):Append('Technique');
		else
			dlgAnalyse:GetWindowName('discipline'..i):Append('*');
		end
	end
	local idxcritere = 1;
	matrice.lignegauche = 0;
	for i = 1, 10 do
		if matrice['analyseGauche'..i] then
			local etou = nil;
			if string.find( matrice['analyseGauche'..i], 'ET') then
				etou = 'ET';
			elseif string.find( matrice['analyseGauche'..i], 'OU') then
				etou = 'OU';
			end
			SetAnalyseGauche(matrice['analyseGauche'..i], etou);
		end
	end
	-- Bind
	tbanalyse:Bind(eventType.MENU, 
			function(evt) 
				matrice.dialog = dlgAnalyse;
				matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
				matrice.action = 'nada';
				dlgAnalyse:Bind(eventType.TIMER, OnTimer, matrice.timer);
				TimerDialogInit();
				OnSavedlgAnalyse();
				matrice.action = 'close';
			end, btnSaveEdit);
	tbanalyse:Bind(eventType.MENU, 
			function(evt) 
				matrice.dialog = dlgAnalyse;
				matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
				matrice.action = 'nada';
				dlgAnalyse:Bind(eventType.TIMER, OnTimer, matrice.timer);
				TimerDialogInit();
				local cmd = 'Delete From Evenement_Matrice Where Code_evenement = '..matrice.code_evenement.." And Cle Like 'analyseGauche%'";
				base:Query(cmd);
				matrice.analyseGaucheDiscipline = nil;
				matrice.analyseGaucheListe = nil;
				for i = 1, 10 do
					matrice['analyseGauche'..i] = nil;
				end
				matrice.action = 'close';
			end, btnRAZ);
	tbanalyse:Bind(eventType.MENU, 
			function(evt) 
				dlgAnalyse:EndModal(idButton.CANCEL)
			end, btnClose);
	dlgAnalyse:ShowModal()
end

function AffichedlgFiltre()	-- boîte de dialogue pour le filtrage des concurrents.
	dlgFiltre = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Paramétrage des impressions', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgFiltre:LoadTemplateXML({ 
		xml = './res/res.xml', 	
		node_name = 'root/panel',
		node_attr = 'name',
		node_value = 'filter_concurrent',
		params = {Data = matrice.filter_concurrent}
	});

	-- Toolbar 
	local tb = dlgFiltre:GetWindowName('tb');
	tb:AddStretchableSpace();
	local btnSaveEdit = tb:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tb:AddSeparator();
	local btnClose = tb:AddTool("Retour", "./res/32x32_exit.png");
	tb:Bind(eventType.MENU, function(evt) dlgFiltre:EndModal(idButton.CANCEL) end, btnClose);
	tb:AddStretchableSpace();

	tb:Realize();

	-- Initialisation des controles et affectation des variables
	for i = 1, 14 do
		dlgFiltre:GetWindowName('align'..i):Append('left');
		dlgFiltre:GetWindowName('align'..i):Append('center');
		dlgFiltre:GetWindowName('align'..i):Append('right');
	end
				
	tColonnes = matrice.imprimerColonnes:Split('|');
	colonnes = {}
	for i = 1, #tColonnes do
		arConfigColonnes = tColonnes[i]:Split(',');
		colonnes[i] = {Colonne = arConfigColonnes[1], Label = arConfigColonnes[2], Align = arConfigColonnes[3], Imprimer = tonumber(arConfigColonnes[4]) or 0, Afficher = arConfigColonnes[4]}
		if colonnes[i].Imprimer == 0 then
			dlgFiltre:GetWindowName('chk'..i):SetValue(false);
		else
			dlgFiltre:GetWindowName('chk'..i):SetValue(true);
		end
		dlgFiltre:GetWindowName('label'..i):SetValue(colonnes[i].Label);
		dlgFiltre:GetWindowName('align'..i):SetValue(colonnes[i].Align);
		
	end

	-- Bind
	tbconfigcolonnes:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgFiltre;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgFiltre:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgFiltre();
			matrice.action = 'close';
		end, btnSaveEdit);

	tbconfigcolonnes:Bind(eventType.MENU, 
		function(evt) 
			dlgFiltre:EndModal(idButton.CANCEL)
		end, btnClose);
	dlgFiltre:ShowModal()
end

function AffichedlgColonne()	-- boîte de dialogue pour la sélection des colonnes à imprimer.
	dlgColonne = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Paramétrage des impressions', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgColonne:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'configcolonnes', 		-- Facultatif si le node_name est unique ...
		params = {Activite = matrice.comboActivite, Saison = matrice.Saison}
	});

	-- Toolbar 
	local tbconfigcolonnes = dlgColonne:GetWindowName('tbconfigcolonnes');
	tbconfigcolonnes:AddStretchableSpace();
	local btnSaveEdit = tbconfigcolonnes:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbconfigcolonnes:AddSeparator();
	local btnClose = tbconfigcolonnes:AddTool("Retour", "./res/32x32_exit.png");
	tbconfigcolonnes:Bind(eventType.MENU, function(evt) dlgColonne:EndModal(idButton.CANCEL) end, btnClose);
	tbconfigcolonnes:AddStretchableSpace();

	tbconfigcolonnes:Realize();

	-- Initialisation des controles et affectation des variables
	for i = 1, 14 do
		dlgColonne:GetWindowName('align'..i):Append('left   ');
		dlgColonne:GetWindowName('align'..i):Append('   center');
		dlgColonne:GetWindowName('align'..i):Append('      right');
	end
	dlgColonne:GetWindowName('chk12'):Enable(matrice.comboListe1);
	dlgColonne:GetWindowName('comboListe1'):Enable(matrice.comboListe1);
	dlgColonne:GetWindowName('comboListe1Classement'):Enable(matrice.comboListe1);
	dlgColonne:GetWindowName('chk13'):Enable(matrice.comboListe2);
	dlgColonne:GetWindowName('comboListe2'):Enable(matrice.comboListe2);
	dlgColonne:GetWindowName('comboListe2Classement'):Enable(matrice.comboListe2);
	
	dlgColonne:GetWindowName('comboListe1'):SetTable(tListe, 'Code_liste', 'Code_liste, Commentaire');
	dlgColonne:GetWindowName('comboListe2'):SetTable(tListe, 'Code_liste', 'Code_liste, Commentaire');
	dlgColonne:GetWindowName('comboListe1Classement'):SetTable(tType_Classement, 'Code', 'Code');
	dlgColonne:GetWindowName('comboListe2Classement'):SetTable(tType_Classement, 'Code', 'Code');

	dlgColonne:GetWindowName('comboListePrimaute'):Append('au classement');
	dlgColonne:GetWindowName('comboListePrimaute'):Append('aux points');
	dlgColonne:GetWindowName('comboListePrimaute'):SetValue(matrice.comboListePrimaute);
	
	
	tColonnes = matrice.imprimerColonnes:Split('|');
	colonnes = {}
	for i = 1, #tColonnes do
		arConfigColonnes = tColonnes[i]:Split(',');
		colonnes[i] = {Colonne = arConfigColonnes[1], Label = arConfigColonnes[2], Align = arConfigColonnes[3], Imprimer = tonumber(arConfigColonnes[4]) or 0, Afficher = arConfigColonnes[4]}
		if colonnes[i].Imprimer == 0 then
			dlgColonne:GetWindowName('chk'..i):SetValue(false);
		else
			dlgColonne:GetWindowName('chk'..i):SetValue(true);
		end
		dlgColonne:GetWindowName('label'..i):SetValue(colonnes[i].Label);
		dlgColonne:GetWindowName('align'..i):SetValue(colonnes[i].Align);
		
		if i == 2 then
			dlgColonne:GetWindowName('chk2'):SetValue(true);
		end
	end


	-- Bind
	dlgColonne:GetWindowName('comboListePrimaute'):Enable(false);
	tbconfigcolonnes:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgColonne;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgColonne:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgColonne();
			matrice.action = 'close';
		end, btnSaveEdit);
	for i =12, 13 do
		if matrice['comboListe'..(i-11)] and matrice['comboListe'..(i-11)..'Classement'] then
			dlgColonne:GetWindowName('comboListe'..(i-11)):SetValue(matrice['comboListe'..(i-11)]);
			dlgColonne:GetWindowName('comboListe'..(i-11)..'Classement'):SetValue(matrice['comboListe'..(i-11)..'Classement']);
			dlgColonne:GetWindowName('chk'..(i-11)):SetValue(true);
			if dlgColonne:GetWindowName('chk12'):GetValue() == true or dlgColonne:GetWindowName('chk13'):GetValue() == true then
				dlgColonne:GetWindowName('comboListePrimaute'):Enable(true);
			end
		end
		
		dlgColonne:Bind(eventType.CHECKBOX, 
			function(evt) 
				if dlgColonne:GetWindowName('chk12'):GetValue() == false and dlgColonne:GetWindowName('chk13'):GetValue() == false then
					dlgColonne:GetWindowName('comboListePrimaute'):Enable(false);
				else
					dlgColonne:GetWindowName('comboListePrimaute'):Enable(true);
				end
			end,
			dlgColonne:GetWindowName('chk'..i));
	end


	tbconfigcolonnes:Bind(eventType.MENU, 
			function(evt) 
				dlgColonne:EndModal(idButton.CANCEL)
			end, btnClose);
	dlgColonne:ShowModal();
end

function AffichedlgColonne2()		-- boîte de dialogue pour le choix des colonnes à imprimer pour les courses (Tps, Clt etc.)
	dlgColonne2 = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Paramétrage des impressions', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgColonne2:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'configcolonnes2' 		-- Facultatif si le node_name est unique ...
	});

	-- Toolbar 
	

	local tbconfigcolonnes2 = dlgColonne2:GetWindowName('tbconfigcolonnes2');
	tbconfigcolonnes2:AddStretchableSpace();
	local btnSaveEdit = tbconfigcolonnes2:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbconfigcolonnes2:AddSeparator();
	local btnLabelRAZ = tbconfigcolonnes2:AddTool("Revenir aux labels par défaut", "./res/32x32_clear.png");
	tbconfigcolonnes2:AddSeparator();
	local btnClose = tbconfigcolonnes2:AddTool("Retour", "./res/32x32_exit.png");
	tbconfigcolonnes2:AddStretchableSpace();
	tbconfigcolonnes2:Realize();

	matrice.imprimerBloc2 = matrice.imprimerBloc2 or 'Clt,0|Tps,0|Diff,0|Pts,1|Cltrun,0|Tpsrun,0|Diffrun,0|Ptsrun,0|Ptstotal,0';
	if string.find(matrice.imprimerBloc2, 'EtapeClt') then
		matrice.imprimerBloc2 = string.sub(matrice.imprimerBloc2,1, -23)
	end
	colonnes1Course = matrice.imprimerBloc1:Split('|');
	arColonnes1Course = {}
	for i = 1, #colonnes1Course do
		arConfigColonnes1 = colonnes1Course[i]:Split(',');
		if #arConfigColonnes1 < 3 then 
			local label = arConfigColonnes1[1];
			if string.find(label, 'run') then label = 'M'; end
			label = string.gsub(label, 'Ptstotal', 'Total');
			label = string.gsub(label, 'Etape', '');
			table.insert(arConfigColonnes1, label); 
		end
		arColonnes1Course[i] = {Colonne = arConfigColonnes1[1], Align = 'center', Imprimer = tonumber(arConfigColonnes1[2]) or 0, Label = arConfigColonnes1[3]}
		if arColonnes1Course[i].Imprimer == 0 then
			dlgColonne2:GetWindowName('1chk'..i):SetValue(false);
		else
			dlgColonne2:GetWindowName('1chk'..i):SetValue(true);
		end
		dlgColonne2:GetWindowName('1label'..i):SetValue(arConfigColonnes1[3]);
	end
	colonnes2Course = matrice.imprimerBloc2:Split('|');
	arColonnes2Course = {}
	for i = 1, #colonnes2Course do
		arConfigColonnes2 = colonnes2Course[i]:Split(',');
		arColonnes2Course[i] = {Colonne = arConfigColonnes2[1], Align = 'center', Imprimer = tonumber(arConfigColonnes2[2]) or 0}
		if arColonnes2Course[i].Imprimer == 0 then
			dlgColonne2:GetWindowName('2chk'..i):SetValue(false);
		else
			dlgColonne2:GetWindowName('2chk'..i):SetValue(true);
		end
		dlgColonne2:GetWindowName('2chk'..i):Enable(matrice.bloc2 == true);
	end
	tColonnes3 = matrice.imprimerCombiSaut:Split('|');
	colonnes3 = {}
	for i = 1, #tColonnes3 do
		tConfigColonnes3 = tColonnes3[i]:Split(',');
		colonnes3[i] = {Colonne = tConfigColonnes3[1], Align = 'center', Imprimer = tonumber(tConfigColonnes3[2]) or 0}
		if colonnes3[i].Imprimer == 0 then
			dlgColonne2:GetWindowName('3chk'..i):SetValue(false);
		else
			dlgColonne2:GetWindowName('3chk'..i):SetValue(true);
		end
		dlgColonne2:GetWindowName('3chk'..i):Enable(matrice.combisaut == true);
	end
	dlgColonne2:GetWindowName('numPenalisationSaut'):SetValue(matrice.numPenalisationSaut);
	dlgColonne2:GetWindowName('numPenalisationSaut'):Enable(matrice.combisaut)

	-- Bind
	tbconfigcolonnes2:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgColonne2;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgColonne2:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgColonne2();
			matrice.action = 'close';
		end, 
		btnSaveEdit);
	tbconfigcolonnes2:Bind(eventType.MENU, 
		function(evt) 
			local arlabel1 = {'Clt','Tps','Diff','Pts','Clt','Tps','Diff','M.','Total','Clt','Pts'};
			for i = 1, #arlabel1 do
				dlgColonne2:GetWindowName('1label'..i):SetValue(arlabel1[i]);
			end
		end, 
		btnLabelRAZ);
	tbconfigcolonnes2:Bind(eventType.MENU, 
		function(evt) dlgColonne2:EndModal(idButton.CANCEL) 
	end, btnClose);
	dlgColonne2:ShowModal();
end

function OnChangeColonne(colonne)
	if colonne:len() == 0 then
		for i = 1, 20 do
			dlgColonne3:GetWindowName('val'..i):SetValue('');
			dlgColonne3:GetWindowName('align'..i):SetValue('');
			dlgColonne3:GetWindowName('align'..i):Enable(false);
		end
		return;
	end
	local cmd = 'Select '..colonne..' From Resultat Where Code_evenement in ('..matrice.Evenement_selection..') And Not '..colonne..' = "" Group By '..colonne..' Limit 20 ';
	tColonne = base:TableLoad(cmd);
	ReplaceTableEnvironnement(tColonne, '_Colonne');
	local label = colonne..'_align';	-- Ex : An_align : 2003,left|2004,right 
	local talign = {};
	if matrice[label] then								-- Ex matrice[label] = 2003,left|2004,right
		local tvaleurs = matrice[label]:Split('|');		-- tvaleurs[1] = 2003,left, tvaleurs[2] = 2004,right
		for i = 1, #tvaleurs do
			local tval = tvaleurs[i]:Split(',');
			talign[tval[1]] = tval[2]
		end
	end
	local indexcol = tColonne:GetIndexColumn(colonne);
	local colname = tColonne:GetColumnName(indexcol);
	for i = 1, 20 do
		valeur = tColonne:GetCell(colname, i-1);
		if valeur:len() > 0 then
			dlgColonne3:GetWindowName('val'..i):SetValue(valeur);
			dlgColonne3:GetWindowName('align'..i):Enable(true);
			if tColonne:GetCell(colonne, i-1):len() > 0 then
				if talign[valeur] then
					if talign[valeur] == 'left' then
						dlgColonne3:GetWindowName('align'..i):SetSelection(0);
					elseif talign[valeur] == 'right' then
						dlgColonne3:GetWindowName('align'..i):SetSelection(2);
					else
						dlgColonne3:GetWindowName('align'..i):SetSelection(1);
					end
				else
					dlgColonne3:GetWindowName('align'..i):SetSelection(1);
				end
				dlgColonne3:GetWindowName('align'..i):Enable(true);
			else
				dlgColonne3:GetWindowName('align'..i):SetValue('');
				dlgColonne3:GetWindowName('align'..i):Enable(false);
			end
		else
			dlgColonne3:GetWindowName('val'..i):SetValue('');
			dlgColonne3:GetWindowName('align'..i):SetValue('');
			dlgColonne3:GetWindowName('align'..i):Enable(false);
		end
	end
end

function AffichedlgColonne3()		-- boîte de dialogue pour les alignements spécifiques
	dlgColonne3 = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Paramétrage des alignements spécifiques', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgColonne3:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'configcolonnes3' 		-- Facultatif si le node_name est unique ...
	});

	-- Toolbar 
	local tbconfigcolonnes3 = dlgColonne3:GetWindowName('tbconfigcolonnes3');
	tbconfigcolonnes3:AddStretchableSpace();
	local btnSaveEdit = tbconfigcolonnes3:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbconfigcolonnes3:AddSeparator();
	local btnRAZ = tbconfigcolonnes3:AddTool("Effacer", "./res/32x32_clear.png");
	tbconfigcolonnes3:AddSeparator();
	local btnClose = tbconfigcolonnes3:AddTool("Retour", "./res/32x32_exit.png");
	tbconfigcolonnes3:AddStretchableSpace();

	tbconfigcolonnes3:Realize();

	-- Initialisation des controles et affectation des variables
	dlgColonne3:GetWindowName('colonne'):Clear();
	dlgColonne3:GetWindowName('colonne'):Append('');
	dlgColonne3:GetWindowName('colonne'):Append('Sexe');
	dlgColonne3:GetWindowName('colonne'):Append('Nation');
	dlgColonne3:GetWindowName('colonne'):Append('Comite');
	dlgColonne3:GetWindowName('colonne'):Append('An');
	dlgColonne3:GetWindowName('colonne'):Append('Categ');
	for i = 1, 20 do
		dlgColonne3:GetWindowName('align'..i):Append('à gauche');
		dlgColonne3:GetWindowName('align'..i):Append('	au centre');
		dlgColonne3:GetWindowName('align'..i):Append('		à droite');
		dlgColonne3:GetWindowName('align'..i):Enable(false);
	end
	

	-- Bind
	dlgColonne3:Bind(eventType.COMBOBOX, 
			function(evt)
				OnChangeColonne(dlgColonne3:GetWindowName('colonne'):GetValue());
			end, dlgColonne3:GetWindowName('colonne'));
	tbconfigcolonnes3:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgColonne3;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgColonne3:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgColonne3(dlgColonne3:GetWindowName('colonne'):GetValue(), false);
			matrice.action = 'close';
		end, 
		btnSaveEdit);
	tbconfigcolonnes3:Bind(eventType.MENU, 
		function(evt) 
			matrice.dialog = dlgColonne3;
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgColonne3:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgColonne3(dlgColonne3:GetWindowName('colonne'):GetValue(), true);
			matrice.action = 'close';
		end, 
		btnRAZ);
	tbconfigcolonnes3:Bind(eventType.MENU, 
		function(evt) dlgColonne3:EndModal(idButton.CANCEL) 
	end, btnClose);
	dlgColonne3:ShowModal();
end

function BuildTableRanking(indice_filtrage)
	matrice.TitrePrn = matrice.Titre;
	matrice.TitreAdd = nil;
	indice_filtrage = indice_filtrage or 0;
	if not matrice.cle_filtrage then
		matrice.cle_filtrage = "$(Sexe):In('"..matrice.comboSexe.."')";
	end
	matrice.typeBuild = 1;
	matrice.prendre_manche = matrice.prendre_manche or false;
	for bloc = 1, 2 do
		if bloc == 2 and not matrice.Bloc2 then
			break;
		end
		local arImprimerBloc = matrice['imprimerBloc'..bloc]:Split('|');
		if matrice.prendre_manche == true then
			break;
		end
		for i = 1, #arImprimerBloc do
			local arcol = arImprimerBloc[i]:Split(',')
			for j = 1, #arcol do
				local col = arcol[1];
				local imprimer = tonumber(arcol[2]) or 0;
				if string.find(col, 'run') and imprimer == 1 then
					matrice.prendre_manche = true;
					break;
				end
			end
		end
	end
	local cmd = '';
	local col_resultat_par = '';
	if indice_filtrage == 0 then
		cmd = 'Select Code_coureur,Sexe From Resultat Where Code_evenement in('..matrice.Evenement_selection..') Group By Code_coureur, Sexe';
	else 
		col_resultat_par = matrice.tGroupesCalcul[indice_filtrage].ColGroupe; 
		cmd = 'Select Code_coureur, Sexe, '..col_resultat_par..' From Resultat Where Code_evenement in('..matrice.Evenement_selection..') Group By Code_coureur, Sexe, '..col_resultat_par;
	end
	tMatrice_Ranking = base:TableLoad(cmd);
	local filter = "$(Sexe):In('"..matrice.comboSexe.."')";
	tMatrice_Ranking:Filter(filter, true);
	local sexe = ' Hommes';
	if matrice.comboSexe == 'F' then
		sexe = ' Dames';
	end

	if indice_filtrage > 0 then
		col_resultat_par = matrice.tGroupesCalcul[indice_filtrage].ColGroupe; 
		filter = "$("..col_resultat_par.."):In('"..matrice.tGroupesCalcul[indice_filtrage].Groupe.."')";
		tMatrice_Ranking:Filter(filter, true);
		matrice.TitreAdd = '\nClassement '..matrice.tGroupesCalcul[indice_filtrage].Groupe..sexe;
	end
	ReplaceTableEnvironnement(tMatrice_Ranking, '_tMatrice_Ranking');
	if matrice.comboEntite == 'FIS' then
		tMatrice_Ranking:AddColumn({ name = 'Code_FFS', label = 'Code_FFS', type = sqlType.TEXT, width = 15, style = sqlStyle.NULL});
	end
 	tMatrice_Ranking:AddColumn({ name = 'Clt', label = 'Clt', type = sqlType.LONG, style = sqlStyle.NULL});
 	tMatrice_Ranking:AddColumn({ name = 'Dossard', label = 'Dossard', type = sqlType.LONG, style = sqlStyle.NULL});
 	tMatrice_Ranking:AddColumn({ name = 'Rang', label = 'Rang', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Nom', label = 'Nom', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Prenom', label = 'Prenom', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
 	tMatrice_Ranking:AddColumn({ name = 'Identite', label = 'Identite', type = sqlType.TEXT, width = 61, style = sqlStyle.NULL});
	local colindex = tMatrice_Ranking:GetIndexColumn('Sexe');
	if colindex < 0 then
		tMatrice_Ranking:AddColumn({ name = 'Sexe', label = 'Sexe', type = sqlType.TEXT, width = 1, style = sqlStyle.NULL});
      end
	tMatrice_Ranking:AddColumn({ name = 'An', label = 'An', type = sqlType.LONG, style = sqlStyle.NULL});
	colindex = tMatrice_Ranking:GetIndexColumn('Categ');
	if colindex < 0 then
		tMatrice_Ranking:AddColumn({ name = 'Categ', label = 'Categ', type = sqlType.TEXT, width = 8, style = sqlStyle.NULL});
      end
	tMatrice_Ranking:AddColumn({ name = 'Nation', label = 'Nation', type = sqlType.TEXT, width = 3, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Comite', label = 'Comite', type = sqlType.TEXT, width = 3, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Club', label = 'Club', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Club_long', label = 'Club', type = sqlType.TEXT, width = 75, style = sqlStyle.NULL});
	colindex = tMatrice_Ranking:GetIndexColumn('Groupe');
	if colindex < 0 then
		tMatrice_Ranking:AddColumn({ name = 'Groupe', label = 'Groupe', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
      end
	tMatrice_Ranking:AddColumn({ name = 'Equipe', label = 'Equipe', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Critere', label = 'Critere', type = sqlType.TEXT, width = 30, style = sqlStyle.NULL});
 	tMatrice_Ranking:AddColumn({ name = 'Point', label = 'Point', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Code_epreuve', label = 'Code_epreuve', type = sqlType.LONG, style = sqlStyle.NULL});
 	tMatrice_Ranking:AddColumn({ name = 'Pts', label = 'Pts', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_FFS', label = 'Clt_FFS', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_FFS', label = 'Pts_FFS', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_SL', label = 'Clt_SL', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_SL', label = 'Pts_SL', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_GS', label = 'Clt_GS', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_GS', label = 'Pts_GS', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_SG', label = 'Clt_SG', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_SG', label = 'Pts_SG', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_DH', label = 'Clt_DH', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_DH', label = 'Pts_DH', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_vitesse', label = 'Clt_vitesse', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_vitesse', label = 'Pts_vitesse', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_technique', label = 'Clt_technique', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_technique', label = 'Pts_technique', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_mini', label = 'Pts_mini', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_liste1', label = 'Clt_liste1', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_liste1', label = 'Pts_liste1', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_liste2', label = 'Clt_liste2', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_liste2', label = 'Pts_liste2', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Delta', label = 'Delta', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_inscription', label = 'Clt_inscription', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_inscription', label = 'Pts_inscription', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_last_discipline', label = 'Clt_last_discipline', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_last_discipline', label = 'Pts_last_discipline', type = sqlType.DOUBLE, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Clt_bloc1', label = 'Clt_bloc1', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Pts_bloc1', label = 'Pts_bloc1', type = sqlType.DOUBLE, style = sqlStyle.NULL});

	for row = 0, tMatrice_Courses:GetNbRows() -1 do
		local idxcourse = row + 1;
		local discipline = tMatrice_Courses:GetCell('Code_discipline', row);
		tMatrice_Ranking:AddColumn({ name = 'Code_evenement'..idxcourse, label = 'Code_evenement'..idxcourse, type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Codex'..idxcourse, label = 'Codex'..idxcourse, type = sqlType.TEXT, width = 15, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Course_prise'..idxcourse, label = 'Course_prise'..idxcourse, type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Manche_prise'..idxcourse, label = 'Manche_prise'..idxcourse, type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Selection'..idxcourse, label = 'Selection'..idxcourse, type = sqlType.TEXT, width = 100, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Clt'..idxcourse, label = 'Clt'..idxcourse, type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Tps'..idxcourse, label = 'Tps'..idxcourse, type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Tps'..idxcourse..'_diff', label = 'Tps'..idxcourse..'_diff', type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Pts'..idxcourse, label = 'Pts'..idxcourse, type = sqlType.DOUBLE, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Run'..idxcourse..'_best', label = 'Run'..idxcourse..'_best', type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Clt'..idxcourse..'_best', label = 'Clt'..idxcourse..'_best', type = sqlType.LONG, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Pts'..idxcourse..'_best', label = 'Pts'..idxcourse..'_best', type = sqlType.DOUBLE, style = sqlStyle.NULL});
		tMatrice_Ranking:AddColumn({ name = 'Pts'..idxcourse..'_total', label = 'Pts'..idxcourse..'_total', type = sqlType.DOUBLE, style = sqlStyle.NULL});
		for idxrun = 1, tMatrice_Courses:GetCellInt('Nombre_de_manche', row) do
			if discipline == 'CS' and idxrun == 1 then		-- manche de saut
				tMatrice_Ranking:AddColumn({ name = 'Lng'..idxcourse..'_saut', label = 'Lng'..idxcourse..'_saut', type = sqlType.TEXT, width = 10, style = sqlStyle.NULL});
				tMatrice_Ranking:AddColumn({ name = 'Pts'..idxcourse..'_saut'..idxrun, label = 'Pts'..idxcourse..'_saut', type = sqlType.DOUBLE, style = sqlStyle.NULL});
			end
			tMatrice_Ranking:AddColumn({ name = 'Clt'..idxcourse..'_run'..idxrun, label = 'Clt'..idxcourse..'_run'..idxrun, type = sqlType.LONG, style = sqlStyle.NULL});
			tMatrice_Ranking:AddColumn({ name = 'Tps'..idxcourse..'_run'..idxrun, label = 'Tps'..idxcourse..'_run'..idxrun, type = sqlType.LONG, style = sqlStyle.NULL});
			tMatrice_Ranking:AddColumn({ name = 'Tps'..idxcourse..'_run'..idxrun..'_diff', label = 'Tps'..idxcourse..'_run'..idxrun..'_diff', type = sqlType.LONG, style = sqlStyle.NULL});
			tMatrice_Ranking:AddColumn({ name = 'Pts'..idxcourse..'_run'..idxrun, label = 'Pts'..idxcourse..'_run'..idxrun, type = sqlType.DOUBLE, style = sqlStyle.NULL});
		end
	end
	tMatrice_Ranking:AddColumn({ name = 'Analyse1', label = 'Analyse1', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Analyse2', label = 'Analyse2', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Analyse3', label = 'Analyse3', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Analyse4', label = 'Analyse4', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Analyse5', label = 'Analyse5', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Analyse_groupe', label = 'Analyse_groupe', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Nb_depart', label = 'Nb_depart', type = sqlType.LONG, style = sqlStyle.NULL});
	tMatrice_Ranking:AddColumn({ name = 'Nb_etape', label = 'Nb_etape', type = sqlType.LONG, style = sqlStyle.NULL});

	for i = 0, tMatrice_Ranking:GetNbColumns() -1 do
		if string.find(tMatrice_Ranking:GetColumnName(i), 'Clt') then
			tMatrice_Ranking:ChangeColumn(tMatrice_Ranking:GetColumnName(i), 'ranking');
		end
		if string.find(tMatrice_Ranking:GetColumnName(i), 'Tps') then
			tMatrice_Ranking:ChangeColumn(tMatrice_Ranking:GetColumnName(i), 'chrono');
		end
	end
	if matrice.texteImprimerClubLong == 'Oui' then
		local cmd = 'Select * From Club';
		base:TableLoad(tClub, cmd);
	end
	matrice.ajouter = {};
	for row_course = 0, tMatrice_Courses:GetNbRows() -1 do
		arResultat_Manchex = {};
		local nombre_de_manche = tMatrice_Courses:GetCellInt('Nombre_de_manche', row_course);
		local idxcourse = row_course + 1;
		local discipline = tMatrice_Courses:GetCell('Code_discipline', row_course);
		local code_evenement = tMatrice_Courses:GetCellInt('Code', row_course);
		local codex = tMatrice_Courses:GetCell('Codex', row_course);
		local cmd = 'Select * From Resultat Where Code_evenement = '..code_evenement..' Order By Code_coureur';
		base:TableLoad(tResultat, cmd);
		if matrice.Cle_filtrage then
			tResultat:Filter(matrice.Cle_filtrage, true);
		end
		for row = 0, tMatrice_Ranking:GetNbRows() -1 do
			tMatrice_Ranking:SetCell('Code_evenement'..idxcourse, row, code_evenement);
			tMatrice_Ranking:SetCell('Codex'..idxcourse, row, codex);
			local coltps = 'Tps'..idxcourse;
			local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', row);
			if matrice.comboEntite == 'FIS' then
				base:TableLoad(tCorrespondance, "Select * From Correspondance Where Code1 = '"..code_coureur.."'");
				if tCorrespondance:GetNbRows() > 0 then
					tMatrice_Ranking:SetCell('Code_FFS', row, tCorrespondance:GetCell('Code2', 0));
				end
			else
				tMatrice_Ranking:SetCell('Code_FFS', row, code_coureur);
			end
			local tps = -1;
			local identite = nil;
			local r = tResultat:GetIndexRow('Code_coureur', code_coureur);
			if r and r >= 0 then
				tps = tResultat:GetCellInt('Tps', r, -1);
				tMatrice_Ranking:SetCell(coltps, row, tps);
				local nom = tMatrice_Ranking:GetCell('Nom', row);
				if nom:len() == 0 then
					tMatrice_Ranking:SetCell('Nom', row, tResultat:GetCell('Nom', r));
					tMatrice_Ranking:SetCell('Prenom', row, tResultat:GetCell('Prenom', r));
					tMatrice_Ranking:SetCell('Identite', row, tResultat:GetCell('Nom', r)..' '..tResultat:GetCell('Prenom', r));
					tMatrice_Ranking:SetCell('Sexe', row, tResultat:GetCell('Sexe', r));
					tMatrice_Ranking:SetCell('An', row, tResultat:GetCellInt('An', r));
					tMatrice_Ranking:SetCell('Categ', row, tResultat:GetCell('Categ', r));
					tMatrice_Ranking:SetCell('Nation', row, tResultat:GetCell('Nation', r));
					tMatrice_Ranking:SetCell('Comite', row, tResultat:GetCell('Comite', r));
					tMatrice_Ranking:SetCell('Club', row, tResultat:GetCell('Club', r));
					tMatrice_Ranking:SetCell('Code_epreuve', row, tResultat:GetCellInt('Code_epreuve', r));
				end
				local club = tMatrice_Ranking:GetCell('Club', row);
				if matrice.texteImprimerClubLong == 'Oui' and club:len() > 0 then
					local s = tClub:GetIndexRow('Nom_reduit', club);
					if s and s >= 0 then
						tMatrice_Ranking:SetCell('Club_long', row, tClub:GetCell('Nom_complet', s));
					else
						tMatrice_Ranking:SetCell('Club_long', row, club);
					end
				end
				if tMatrice_Ranking:GetCell('Groupe', row):len() == 0 then
					tMatrice_Ranking:SetCell('Groupe', row, tResultat:GetCell('Groupe', r));
				end
				if tMatrice_Ranking:GetCell('Equipe', row):len() == 0 then
					tMatrice_Ranking:SetCell('Equipe', row, tResultat:GetCell('Equipe', r));
				end
				if tMatrice_Ranking:GetCell('Critere', row):len() == 0 then
					tMatrice_Ranking:SetCell('Critere', row, tResultat:GetCell('Critere', r));
				end
				if row_course == tMatrice_Courses:GetNbRows() -1 then
					tMatrice_Ranking:SetCell('Dossard', row, tResultat:GetCellInt('Dossard', r));
					tMatrice_Ranking:SetCell('Point', row, tResultat:GetCellDouble('Point', r));
				end
			end
		end
		for idxrun = 1, nombre_de_manche do
			local coltpsrun = 'Tps'..idxcourse..'_run'..idxrun;
			local cmd = 'Select * From Resultat_Manche Where Code_evenement = '..code_evenement..' And Code_manche = '..idxrun; 
			base:TableLoad(tResultat_Manche, cmd)
			local rm = -1;
			for row = 0, tMatrice_Ranking:GetNbRows() -1 do
				local code_coureur = tMatrice_Ranking:GetCell('Code_coureur', row);
				local tpsm = -1;
				rm = tResultat_Manche:GetIndexRow('Code_coureur', code_coureur);
				if rm and rm >= 0 then
					tpsm = tResultat_Manche:GetCellInt('Tps_chrono', rm);
				end
				tMatrice_Ranking:SetCell(coltpsrun, row, tpsm);
				if idxrun == 1 and discipline == 'CS' then
					local collng = 'Lng'..idxcourse..'saut';
					local lng = tpsm / 1000;
					if tpsm > 0 then
						tMatrice_Ranking:SetCell(collng, row, tpsm / 1000);
						tMatrice_Ranking:SetCell(collng, row, tpsm / 1000);
					else
						tMatrice_Ranking:SetCell(collng, row, 0);
					end
				end
			end
		end
	end
	if matrice.debug == true then
		adv.Alert("Après BuildTableRanking Snapshot('tMatrice_Ranking_apres_build.db3')");
		tMatrice_Ranking:Snapshot('tMatrice_Ranking_apres_build.db3');
	end
end

function BtnPrintAnalyse()
	matrice.next = false;
	matrice.findescalculs = false;
	matrice.panel_name = 'printanalyse';
	LitMatrice();
	LitMatriceCourses(true);
	matrice.findescalculs = false;
	matrice.panel_name = 'print';
	if matrice.comboResultatPar == 'Sans objet' then
		Calculer('printanalyse', 0);
		if not matrice.findescalculs == true then
			dlgConfig:MessageBox(
				"Une erreur est intervenue durant les calculs !!!",
				"Calcul de la matrice "..matrice.Titre, 
				msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
				);
			return;
		end
		OnPrintAnalyse();
	else
		for i = 1, #matrice.tResultatsGroupes do
			if i > 1 then
				matrice.next = true;
			end
			Calculer('printanalyse', i);
			if not matrice.findescalculs == true then
				dlgConfig:MessageBox(
					"Une erreur est intervenue durant les calculs !!!",
					"Calcul de la matrice "..matrice.Titre, 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					);
				return;
			end
			OnPrintAnalyse();
		end
	end
end

function BtnPrint()
	matrice.next = false;
	matrice.findescalculs = false;
	matrice.panel_name = 'print';
	LitMatrice();
	LitMatriceCourses(true);
	matrice.findescalculs = false;
	matrice.panel_name = 'print';
	if matrice.comboResultatPar == 'Sans objet' then
		Calculer('print', 0);
		if not matrice.findescalculs == true then
			dlgConfig:MessageBox(
				"Une erreur est intervenue durant les calculs !!!",
				"Calcul de la matrice "..matrice.Titre, 
				msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
				);
			return;
		end
		OnPrint();
	else
		for i = 1, #matrice.tResultatsGroupes do
			if i > 1 then
				matrice.next = true;
			end
			Calculer('print', i);
			if not matrice.findescalculs == true then
				dlgConfig:MessageBox(
					"Une erreur est intervenue durant les calculs !!!",
					"Calcul de la matrice "..matrice.Titre, 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					);
				return;
			end
			OnPrint();
		end
	end
end

function AfficheMenuParametres()
	local menuContext =  menu.Create();
	local btnCouleurs = menuContext:Append({label="Couleurs des disciplines", image ="./res/32x32_color.png"});
	dlgConfig:Bind(eventType.MENU, AffichedlgParamColor, btnCouleurs);
	local btnCouleurPodium = menuContext:Append({label="Couleurs du Podium", image ="./res/32x32_color.png"});
	dlgConfig:Bind(eventType.MENU, AffichedlgParamColorPodium, btnCouleurPodium);
	local btnParamAnalyse = menuContext:Append({label="de l'analyse des performances.", image ="./res/32x32_ranking.png"});
	dlgConfig:Bind(eventType.MENU, AffichedlgAnalyse, btnParamAnalyse);
	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
end

function AfficheMenuOutils()
	local menuContext =  menu.Create();

	local btnOutils = menuContext:Append({label="Coureurs pouvant figurer dans la matrice", image ="./res/16x16_configure.png"});
	local btnOutils1 = menuContext:Append({label="Inclusion / Exclusion des coureurs", image ="./res/32x32_config.png"});
	local btnOutils2 = menuContext:Append({label="Effacer / copier / remplir des colonnes", image ="./res/32x32_config.png"});
	local btnOutils3 = menuContext:Append({label="Rechercher un script LUA", image ="./res/32x32_param.png"});
	local btnOutils4 = menuContext:Append({label='Créer une nouvelle course', image ="./res/32x32_journal.png"});
	local btnOutils4 = menuContext:Append({label='Propager une colonne de la grille des concurrents', image ="./res/32x32_journal.png"});

	dlgConfig:Bind(eventType.MENU, AffichedlgConfigurationSupport, btnOutils);
	dlgConfig:Bind(eventType.MENU, AffichedlgConfigurationSupport, btnOutils1);
	dlgConfig:Bind(eventType.MENU, AffichedlgCopycolonnes, btnOutils2);
	dlgConfig:Bind(eventType.MENU, AffichedlgScriptLua, btnOutils3);
	dlgConfig:Bind(eventType.MENU, AffichedlgInscription, btnOutils4);
	
	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
	
end

function AfficheMenuFiltres()
	local menuContext =  menu.Create();

	local btnFiltres = menuContext:Append({label="Filtrage des coureurs", image ="./res/32x32_config.png"});
	local btnFiltreParPoint = menuContext:Append({label="Filtrage des coureurs par points", image ="./res/32x32_config.png"});


	dlgConfig:Bind(eventType.MENU, 
		function(evt)
			if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
				dlgConfig:MessageBox(
					"Il n'y a rien à filtrer, la matrice ne contient aucune course.",
					"Merci de saisir une course", 
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					) ;
				return
			end
			local cmd = 'Select * From Resultat Where Code_evenement In(-1,'..matrice.Evenement_selection..") And Sexe = '"..matrice.comboSexe.."'";
			base:TableLoad(tResultat, cmd);
			if tResultat:GetNbRows() > 0 then
				local filterCmd = wnd.FilterConcurrentDialog({ 
					sqlTable = tResultat,
					key = 'cmd'});
				if type(filterCmd) == 'string' and filterCmd:len() > 1 then
					matrice.Cle_filtrage = filterCmd;
					if not string.find(matrice.Cle_filtrage, 'Sexe') then
						matrice.Cle_filtrage = "$(Sexe):In('"..matrice.comboSexe.."')" ..' and '..matrice.Cle_filtrage;
					end
					local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = 'Cle_filtrage'";
					base:Query(cmd);
					AddRowEvenement_Matrice('Cle_filtrage', matrice.Cle_filtrage);
				else
					if dlgConfig:MessageBox(
						"Voulez vous effacer les critères de filtrage\ndes concurrents pour le Challenge ?", 
						"Attention !!!",
						msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
						) == msgBoxStyle.YES then
						local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = 'Cle_filtrage'";
						base:Query(cmd);
						matrice.Cle_filtrage = nil;
					end
				end
			end
		end
		, btnFiltres);

	dlgConfig:Bind(eventType.MENU, AffichedlgVisuFiltrexPoints, btnFiltreParPoint);	
	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
	
end

function AfficheMenuColonnes()
	local menuContext =  menu.Create();

	local btnColonnes1 = menuContext:Append({label="Colonnes principale à imprimer", image ="./res/32x32_param.png"});
	local btnColonnes2 = menuContext:Append({label="Choix des colonnes des courses", image ="./res/32x32_param.png"});
	local btnColonnes3 = menuContext:Append({label="Alignements spéciaux", image ="./res/32x32_param.png"});

	dlgConfig:Bind(eventType.MENU, AffichedlgColonne, btnColonnes1);
	dlgConfig:Bind(eventType.MENU, AffichedlgColonne2, btnColonnes2);
	dlgConfig:Bind(eventType.MENU, AffichedlgColonne3, btnColonnes3);
	
	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
	
end

function AfficheMenuCriteres()
	local menuContext =  menu.Create();

	local btnCritere1 = menuContext:Append({label="Critères simples de calcul par disciplines", image ="./res/32x32_config.png"});
	local btnCritere2 = menuContext:Append({label="Critères de calcul par disciplines et par blocs", image ="./res/32x32_param.png"});
	local btnCritere4 = menuContext:Append({label="Critères de calcul par disciplines, par courses et par manches indépendantes des blocs", image ="./res/32x32_configuration.png"});
	local btnRAZCritere = menuContext:Append({label="Effacer tous les critères de calcul", image ="./res/32x32_configuration.png"});

	dlgConfig:Bind(eventType.MENU, AffichedlgCritere1, btnCritere1);
	dlgConfig:Bind(eventType.MENU, AffichedlgCritere2, btnCritere2);
	dlgConfig:Bind(eventType.MENU, AffichedlgCritere4, btnCritere4);
	dlgConfig:Bind(eventType.MENU, 
		function(evt)
			if dlgConfig:MessageBox(
				"Voulez vous effacer les critères de calculs ?", 
				"Attention !!!",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_WARNING
				) == msgBoxStyle.YES then
				local cmd = 'Delete From Evenement_Matrice Where Code_evenement = '..matrice.code_evenement.." And Cle Like '%critere%'";
				base:Query(cmd);
				matrice.numTypeCritere = 0;		
			end
		end
		, btnRAZCritere);

	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
end

function AfficheMenuCalculer()
	local menuContext =  menu.Create();
	local btnCalculer = menuContext:Append({label="Calculer", image="./res/32x32_ranking.png"});
	local btnAnalyse = menuContext:Append({label="Analyse des performances", image ="./res/32x32_ranking.png"});

	dlgConfig:Bind(eventType.MENU,
		function(evt)
			TimerDialogInit('Calculs et impression en cours');
			BtnPrint()
			if dlgOK then
				dlgOK:Close();
				dlgOK:Delete();
			end
			-- dlgConfig:EndModal(idButton.OK);
		end
		, btnCalculer);
	dlgConfig:Bind(eventType.MENU,
		function(evt)
			matrice.analyseGaucheDiscipline = matrice.analyseGaucheDiscipline or '';
			matrice.analyseGaucheListe = matrice.analyseGaucheListe or 0;
			if matrice.analyseGaucheDiscipline == '' or matrice.analyseGaucheListe == 0 then
				dlgConfig:MessageBox(
				"Vérifiez la liste support et la discipline dans les\nparamètres de l\'analyse !!!", 
				"Attention !!!",
				msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
				);
				return false;
			end
			TimerDialogInit('Calculs et impression en cours');
			BtnPrintAnalyse()
			if dlgOK then
				dlgOK:Close();
				dlgOK:Delete();
			end
			-- dlgConfig:EndModal(idButton.OK);
		end
		, btnAnalyse);

	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
end

function AfficheMenuAide()
	local menuContext =  menu.Create();

	local btnVersion = menuContext:Append({label="Version", image ="./res/vpe32x32_help.png"});
	local btnHelp = menuContext:Append({label="Aide", image ="./res/32x32_sos.png"});

	dlgConfig:Bind(eventType.MENU, AfficheVersion, btnVersion);
	dlgConfig:Bind(eventType.MENU, AfficheAide, btnHelp);
	
	dlgConfig:PopupMenu(menuContext);
	menuContext:Delete();
end

function AffichedlgConfiguration()
	-- Creation de la boîte de dialogue principale
	dlgConfig = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Configuration des paramètres'..matrice.label_matrice, 
		icon='./res/32x32_ffs.png'
		});

	-- Creation des Controles et Placement des controles par le Template XML ...
	dlgConfig:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'matriceconfig' 		-- Facultatif si le node_name est unique ...
	});
	matrice.timer = timer.Create(dlgConfig);
	dlgConfig:Bind(eventType.TIMER, OnTimer, matrice.timer);
	-- remplissage des Combo
	dlgConfig:GetWindowName('comboEntite'):SetTable(tEntite, 'Code', 'Code,Libelle');
	dlgConfig:GetWindowName('comboActivite'):SetTable(tActivite, 'Code', 'Code, Libelle');
	dlgConfig:GetWindowName('Saison'):SetTable(tSaison, 'Code', 'Code, Libelle');
	
	dlgConfig:GetWindowName('comboGarderInfQuota'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgConfig:GetWindowName('comboSexe'):Append("F");
	dlgConfig:GetWindowName('comboSexe'):Append("M");
	dlgConfig:GetWindowName('comboTypePoint'):Append("Points place");
	dlgConfig:GetWindowName('comboTypePoint'):Append("Points course");
	dlgConfig:GetWindowName('comboAbdDsq'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgConfig:GetWindowName('comboTpsDuDernier'):SetTable(tOuiNon, 'Choix', 'Choix');
	
	-- dlgConfig:GetWindowName('comboResultatPar'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgConfig:GetWindowName('comboResultatPar'):SetTable(tResultatPar, 'Choix', 'Choix');
	dlgConfig:GetWindowName('comboTriSortie'):Append("Classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Année et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Catégorie et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Comité et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Club et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Nation et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Groupe et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Equipe et classement");
	dlgConfig:GetWindowName('comboTriSortie'):Append("Critère et classement");
	dlgConfig:GetWindowName('comboPresentationCourses'):Append("Présentation verticale sur fond opaque");
	dlgConfig:GetWindowName('comboPresentationCourses'):Append("Présentation horizontale type Ski Chrono Tour (par défaut)");
	dlgConfig:GetWindowName('comboPresentationCourses'):Append("Présentation verticale sur fond transparent");
	dlgConfig:GetWindowName('comboOrientation'):Append("Portrait");
	dlgConfig:GetWindowName('comboOrientation'):Append("Paysage");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("1.Classement général");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("2.Classement à la manche");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("3.Idem plus le classement général");
	dlgConfig:GetWindowName('comboPrendreBloc1'):Append("7.Meilleure manche de la course");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("1.Classement général");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("2.Classement à la manche");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("3.Idem plus le classement général");
	dlgConfig:GetWindowName('comboPrendreBloc2'):Append("7.MeilleureIdem plus le classement général");

	-- Toolbar 
	local tbedit1 = dlgConfig:GetWindowName('tbedit1');
	tbedit1:AddStretchableSpace();
	local btnSaveEdit = tbedit1:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbedit1:AddSeparator();
	local btnTxtLogo = tbedit1:AddTool("Compléments", "./res/32x32_layer.png");
	tbedit1:AddSeparator();
	
	local strbtnParam = "Couleurs des disciplines"..
					"\nCouleurs du Podium"..
					"\nde l'analyse des performances";
	
	local btnParam = tbedit1:AddTool("Paramètres", "./res/32x32_tools.png", strbtnParam);
	tbedit1:AddSeparator();
	local strbtnColonnes = "Colonnes principale à imprimer"..
					"\nChoix des colonnes des courses"..
					"\nAlignements spéciaux";
	
	
	local btnColonnes = tbedit1:AddTool("Param. des colonnes", "./res/32x32_divide_row.png", strbtnColonnes);
	tbedit1:AddSeparator();

	local strbtnOutils = "Coureurs pouvant figurer dans la matrice"..
					"\nInclusion / Exclusion des coureurs"..
					"\nEffacer / copier / remplir des colonnes"..
					"\nRechercher un script LUA"..
					"\nCréer une nouvelle course";
	local btnOutils = tbedit1:AddTool("Outils", "./res/32x32_tools.png", strbtnOutils);

	tbedit1:AddSeparator();
	
	local strBtnFiltres = "Filtrage des coureurs"..
						"\nFiltrage des coureurs par points"..
						"\nRegroupement des courses";
	local btnFiltrage = tbedit1:AddTool("Filtres", "./res/32x32_tools.png", strBtnFiltres);

	tbedit1:AddSeparator();
	local btnVisuCourses = tbedit1:AddTool("Visu Courses", "./res/32x32_pencil.png");
	tbedit1:AddSeparator();
	
	
	local strbtn_parametrage = "Paramétrage des calculs"..
							"\nCritères simples de calcul par disciplines"..
							"\nCritères de calcul par disciplines et par blocs"..
							"\nCritères de calcul par disciplines, par courses et par manches indépendantes des blocs"..
							"\nEffacer tous les critères de calcul";
	local btn_parametrage = tbedit1:AddTool("Param. des calculs", "./res/32x32_config.png", "Paramétrage des calculs");


	local btnPrint = tbedit1:AddTool("Calculer", "./res/32x32_ranking.png", "Calculer\nAnalyse des performances");
	tbedit1:AddSeparator();
	local btnRetour = tbedit1:AddTool("Sortie", "./res/32x32_exit.png");
	tbedit1:AddSeparator();
	local btnMenuVersion = tbedit1:AddTool("Versions", "./res/vpe32x32_help.png", "Versions\nAide");
	tbedit1:AddStretchableSpace();
	tbedit1:Realize();
	
	-- local tbedit1 = dlgConfig:GetWindowName('tbedit1');
	-- menuFiltres:Enable(btnFiltreParPoint:GetId(), false) ;


	-- Bind
	wnd.GetParentFrame():Bind(eventType.CURL, OnCurlReturn);
	tbedit1:Bind(eventType.MENU, 
		function(evt) 
			if base ~= nil then
				base:Delete();
				base = nil;
			end
			matrice.findescalculs = false;
			dlgConfig:EndModal(idButton.CANCEL) 
		end, btnRetour);
	tbedit1:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = 'dlgConfig';
			matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
			matrice.action = 'nada';
			dlgConfig:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSavedlgConfiguration();
		end, btnSaveEdit);
	tbedit1:Bind(eventType.MENU, AfficheMenuParametres, btnParam);
	tbedit1:Bind(eventType.MENU, AffichedlgAnalyse, btnParamAnalyse);
	tbedit1:Bind(eventType.MENU, AffichedlgTexte, btnTxtLogo);
	tbedit1:Bind(eventType.MENU, AfficheMenuOutils, btnOutils);
	tbedit1:Bind(eventType.MENU, AfficheMenuFiltres, btnFiltres);
	tbedit1:Bind(eventType.MENU, AfficheMenuColonnes, btnColonnes);
	tbedit1:Bind(eventType.MENU, AfficheMenuCriteres, btn_parametrage);
	tbedit1:Bind(eventType.MENU, 
		function(evt)
			idxcoursestart = 0;
			AffichedlgCourses();
		end
		, btnVisuCourses);
	tbedit1:Bind(eventType.MENU, AfficheMenuCalculer, btnPrint);
	tbedit1:Bind(eventType.MENU, AfficheMenuAide, btnMenuVersion);
			
	dlgConfig:Bind(eventType.TEXT, OnChangenumMinimumArrivee, dlgConfig:GetWindowName('numMinimumArrivee'));
	dlgConfig:Bind(eventType.COMBOBOX, OnChangecomboEntite, dlgConfig:GetWindowName('comboEntite'));
	dlgConfig:Bind(eventType.COMBOBOX, OnChangecomboTpsDuDernier, dlgConfig:GetWindowName('comboTpsDuDernier'));
	dlgConfig:Bind(eventType.COMBOBOX,
		function(evt)
			OnChangecomboPrendreBlocx(1); 
		end,
		dlgConfig:GetWindowName('comboPrendreBloc1'));
		
	dlgConfig:Bind(eventType.COMBOBOX, 
		function(evt)
			OnChangecomboPrendreBlocx(2); 
		end,
		dlgConfig:GetWindowName('comboPrendreBloc2'));
	dlgConfig:Bind(eventType.COMBOBOX, 
		function(evt) 
			matrice.comboTypePoint = dlgConfig:GetWindowName('comboTypePoint'):GetValue();
			OnChangecomboTypePoint(matrice.comboTypePoint);
		end,  
		dlgConfig:GetWindowName('comboTypePoint'));
	dlgConfig:Bind(eventType.COMBOBOX, 
		function(evt)
			matrice.comboActivite = matrice.comboActivite;
			BuildGrilles_Point_Place();
			dlgConfig:GetWindowName('comboGrille'):Clear();
			for i = 0, tGrille_Point_Place:GetNbRows() -1 do
				dlgConfig:GetWindowName('comboGrille'):Append(tGrille_Point_Place:GetCell("Libelle", i));
			end
			dlgConfig:GetWindowName('comboGrille'):SetSelection(0)
			ChargeDisciplines();
		end,  
		dlgConfig:GetWindowName('comboActivite'));
		
	-- lecture et affichage des données. Les bind feront leur effet
	
	LitMatrice(dlgConfig);
	LitMatriceCourses(false);

	if string.find(matrice.comboTypePoint, 'place') then
		dlgConfig:GetWindowName('comboGrille'):Clear();
		for i = 0, tGrille_Point_Place:GetNbRows() -1 do
			dlgConfig:GetWindowName('comboGrille'):Append(tGrille_Point_Place:GetCell('Libelle', i));
		end
		dlgConfig:GetWindowName('comboPrendreBloc1'):Append("4.Général PLUS meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc1'):Append("5.Général OU meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc2'):Append("4.Général PLUS meilleure manche");
		dlgConfig:GetWindowName('comboPrendreBloc2'):Append("5.Général OU meilleure manche");
		for i = 0, 10 do
			dlgConfig:GetWindowName('numPtsPresence'):Append(i);
		end
	end
	dlgConfig:GetWindowName('numArretCalculApres'):Clear();
	dlgConfig:GetWindowName('numArretCalculApres'):Append('');
	if tMatrice_Courses then
		for i = 0, tMatrice_Courses:GetNbRows()-1 do
			dlgConfig:GetWindowName('numArretCalculApres'):Append((i+1)..' - '..tMatrice_Courses:GetCell('Date_epreuve', i)..' - '..tMatrice_Courses:GetCell('Station', i)..' : '..tMatrice_Courses:GetCell('Code_discipline', i));
		end
	end
	-- affectation des variables et set enable des contrôles
	
	SetDatadlgConfiguration();
	SetEnableControldlgConfiguration();
	dlgConfig:ShowModal();
	do return end
end

function OnGetColorDiscipline(ligne)
	local rgb_color = '';;
	colorDialog = wnd.CreateColorDialog({parent = dlgParamColor}, color.Create('255,255,255') );
	if colorDialog:ShowModal() == idButton.OK then
		colorselect = colorDialog:GetColor();
		rgb_color = colorselect:Red()..' '..colorselect:Green()..' '..colorselect:Blue();
	end
	colorDialog:Delete();
	colorDiscipline[ligne].Color = rgb_color;
	return rgb_color;
end

function OnGetColorPodium()
	local rgb_color = '';;
	colorDialog = wnd.CreateColorDialog({parent = dlgParamColor}, color.Create('255,255,255') );
	if colorDialog:ShowModal() == idButton.OK then
		colorselect = colorDialog:GetColor();
		rgb_color = colorselect:Red()..' '..colorselect:Green()..' '..colorselect:Blue();
	end
	colorDialog:Delete();
	return rgb_color;
end

function AffichedlgParamColor()
	colorDiscipline = {};
	local doc = xmlDocument.Create(app.GetPath().."/challenge/matrice_config.xml");
	local node = doc:FindFirst('root/colors');	-- on va chercher les valeurs par défaut des variables des couleurs des disciplines
	node = node:GetChildren();
	while node ~= nil do
		local code_discipline = node:GetName();
		local color = node:GetNodeContent();
		table.insert(colorDiscipline, {Discipline = code_discipline, Color = node:GetNodeContent()});
		node = node:GetNext();
	end
	
	dlgParamColor = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Configuration des couleurs des disciplines', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgParamColor:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'configparamcolor',	-- Facultatif si le node_name est unique ...
		colordisciplines = colorDiscipline
	});

-- local dlgColor = wnd.CreateColorDialog({});

-- dlgColor:ShowModal();
-- local colorselect = dlgColor:GetColor();
-- colorselect:GetRGB();

	-- { "Create", _colorCreate },
	-- { "Red", _colorRed },
	-- { "Green", _colorGreen },
	-- { "Blue", _colorBlue },
	-- { "Alpha", _colorAlpha },

	-- { "GetRGB", _colorGetRGB },

	-- { "__eq", _color__eq },

	local tbconfigparam = dlgParamColor:GetWindowName('tbconfigparam');
	tbconfigparam:AddStretchableSpace();
	local btnDefaut = tbconfigparam:AddTool("Config par défaut", "./res/32x32_clear.png");
	tbconfigparam:AddSeparator();
	local btnClose = tbconfigparam:AddTool("Retour", "./res/32x32_exit.png");

	tbconfigparam:Bind(eventType.MENU, 
		function(evt) 
    -- <SL>196 233 255</SL>
    -- <GS>255 208 255</GS>
    -- <GS1>255 0 255</GS1>
    -- <SG>0 255 0</SG>
    -- <DH>255 255 0</DH>
    -- <SC>255 170 0</SC>
    -- <CS>192 192 192</CS>

			colorDiscipline[1].Color = '196 233 255';		--SL
			colorDiscipline[2].Color = '255 208 255';		--GS
			colorDiscipline[3].Color = '255 0 255';		--GS1
			colorDiscipline[4].Color = '0 255 0';		--SG
			colorDiscipline[5].Color = '255 255 0';		--DH
			colorDiscipline[6].Color = '255 170 0';		--SC
			colorDiscipline[7].Color = '192 192 192';	--CS
			-- colorDiscipline[1].Color = '0 255 255';		--SL
			-- colorDiscipline[2].Color = '255 0 255';		--GS
			-- colorDiscipline[3].Color = '255 0 255';		--GS1
			-- colorDiscipline[4].Color = '0 255 0';		--SG
			-- colorDiscipline[5].Color = '255 255 0';		--DH
			-- colorDiscipline[6].Color = '255 170 0';		--SC
			-- colorDiscipline[7].Color = '192 192 192';	--CS
			for i = 1, #colorDiscipline do
				local code_discipline = colorDiscipline[i].Discipline;
				local node = doc:FindFirst('root/colors/'..code_discipline);
				local rgb_color = colorDiscipline[i].Color;
				node:SetNodeContent(rgb_color);
				local wndTextColor = dlgParamColor:GetWindowName('bgc'..i);
				if wndTextColor ~= nil then
					local objText = wndTextColor:GetObject(0);
					if objText ~= nil then
						local txtColor = string.gsub(rgb_color, ' ', ',');
						objText:SetBkColorStart(color.Create(txtColor));
						objText:Refresh();
					end
				end
			end
			doc:SaveFile();
			tbconfigparam:EndModal(idButton.CANCEL);
		end, btnDefaut);
		
	tbconfigparam:Bind(eventType.MENU, 
		function(evt) 
			tbconfigparam:EndModal(idButton.CANCEL);
		end, btnClose);
	tbconfigparam:AddStretchableSpace();
	tbconfigparam:Realize();

	-- Initialisation des controles et affectation des variables directement dans le XML
	for i = 1, #colorDiscipline do
		dlgParamColor:GetWindowName('discipline'..i):SetValue(colorDiscipline[i].Discipline);
	end
	
	-- Bind
	for i = 1, #colorDiscipline do
		dlgParamColor:Bind(eventType.CHECKBOX, 
			function(evt) 
				if dlgParamColor:GetWindowName('chk'..i):GetValue() == true then
					dlgParamColor:GetWindowName('chk'..i):SetValue(false);
					local code_discipline = colorDiscipline[i].Discipline;
					local node = doc:FindFirst('root/colors/'..code_discipline);
					local rgb_color = OnGetColorDiscipline(i);
					if node and rgb_color:len() > 0 then
						node:SetNodeContent(rgb_color);
						doc:SaveFile();
						local wndTextColor = dlgParamColor:GetWindowName('bgc'..i);
						if wndTextColor ~= nil then
							local objText = wndTextColor:GetObject(0);
							if objText ~= nil then
								local txtColor = string.gsub(rgb_color, ' ', ',');
								objText:SetBkColorStart(color.Create(txtColor));
								objText:Refresh();
							end
						end
			
					end
				end
			end,
			dlgParamColor:GetWindowName('chk'..i));
	end

	tbconfigparam:Bind(eventType.MENU, 
			function(evt) 
				dlgParamColor:EndModal(idButton.CANCEL)
			end, btnClose);
	if dlgParamColor:ShowModal() == idButton.OK then
		dlgParamColor:MessageBox(
				"Enregistrement OK !!!",
				"Paramétrage des couleurs des disciplines", 
				msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
				) 
	end
	if doc then
		doc:Delete();
	end
end

function AffichedlgParamColorPodium()
	local doc_podium = xmlDocument.Create(app.GetPath().."/challenge/matrice_config.xml");
	local node = doc_podium:FindFirst('root/podium');	-- on va chercher les valeurs par défaut des variables des couleurs des disciplines
	local colorpodium = node:GetNodeContent();
	dlgParamColorPodium = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Configuration des couleurs du podium', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgParamColorPodium:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		colorpodium = colorpodium,
		node_value = 'configparamcolorpodium'	-- Facultatif si le node_name est unique ...
	});
	local tbconfigparam = dlgParamColorPodium:GetWindowName('tbconfigparam');
	tbconfigparam:AddStretchableSpace();
	local btnDefaut = tbconfigparam:AddTool("Config par défaut", "./res/32x32_clear.png");
	tbconfigparam:AddSeparator();
	local btnClose = tbconfigparam:AddTool("Retour", "./res/32x32_exit.png");

	tbconfigparam:Bind(eventType.MENU, 
		function(evt) 
			cololorpodium = '0 0 255';		--par défaut
			local doc_podium = xmlDocument.Create(app.GetPath().."/challenge/matrice_config.xml");
			local root = doc_podium:GetRoot()
			local node = doc_podium:FindFirst('root/podium');
			node:SetNodeContent(cololorpodium);
			local wndTextColor = dlgParamColorPodium:GetWindowName('podium');
			if wndTextColor ~= nil then
				local objText = wndTextColor:GetObject(0);
				if objText ~= nil then
					local txtColor = string.gsub(cololorpodium, ' ', ',');
					objText:SetBkColorStart(color.Create(txtColor));
					objText:Refresh();
				end
			end
			doc_podium:SaveFile();
			tbconfigparam:EndModal(idButton.CANCEL);
		end, btnDefaut);
		
	tbconfigparam:Bind(eventType.MENU, 
		function(evt) 
			tbconfigparam:EndModal(idButton.CANCEL);
		end, btnClose);
	tbconfigparam:AddStretchableSpace();
	tbconfigparam:Realize();


	dlgParamColorPodium:Bind(eventType.CHECKBOX, 
		function(evt) 
			if dlgParamColorPodium:GetWindowName('chkpodium'):GetValue() == true then
				dlgParamColorPodium:GetWindowName('chkpodium'):SetValue(false);
				local doc_podium = xmlDocument.Create(app.GetPath().."/challenge/matrice_config.xml");
				local root = doc_podium:GetRoot()
				local node = doc_podium:FindFirst('root/podium');
				local rgb_color = OnGetColorPodium();
				if node and rgb_color:len() > 0 then
					node:SetNodeContent(rgb_color);
					doc_podium:SaveFile();
					local wndTextColor = dlgParamColorPodium:GetWindowName('podium');
					if wndTextColor ~= nil then
						local objText = wndTextColor:GetObject(0);
						if objText ~= nil then
							local txtColor = string.gsub(rgb_color, ' ', ',');
							objText:SetBkColorStart(color.Create(txtColor));
							objText:Refresh();
						end
					end
				end
			end
		end,
		dlgParamColorPodium:GetWindowName('chkpodium'));
	tbconfigparam:Bind(eventType.MENU, 
			function(evt) 
				dlgParamColorPodium:EndModal(idButton.CANCEL)
			end, btnClose);
	if doc_podium then
		doc_podium:Delete();
	end
	dlgParamColorPodium:ShowModal();
end

function AddRowEvenement_Matrice(cle, valeur)		-- ajout d'une ligne clé / valeur dans la table Evenement_Matrice
	local rEvenement_Matrice = tEvenement_Matrice:GetRecord();
	rEvenement_Matrice:SetNull(); 
	rEvenement_Matrice:Set('Code_evenement', matrice.code_evenement);
	rEvenement_Matrice:Set('Cle', cle);
	rEvenement_Matrice:Set('Valeur', valeur);
	base:TableFlush(tEvenement_Matrice, -1, 'Code_evenement, Cle, Valeur');
end

function OnSavedlgFiltre(colonne)	-- lescture et écriture des variables des filtres d'inclusion / exclusion
	local cmd = "Delete From tEvenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like '"..colonne.."_%'";
	base:Query(cmd);
	local filtrein = '';
	local filtreout = '';
	for i = 0, 14 do
		local valeur = dlgVisuFiltrex:GetWindowName('filtrex'..i):GetValue()
		if string.len(valeur) > 1 then
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like '{"..colonne.."}_align:%'";
			base:Query(cmd);
			local racine = colonne..'_align:';		
			local align = dlgVisuFiltrex:GetWindowName('align'..i):GetValue();
			if align ~= 'centre' then
				AddRowEvenement_Matrice(racine..valeur, align);
				matrice.sortirBoucleFiltre = true;
			end
		end
		if dlgVisuFiltrex:GetWindowName('chkinclure'..i):GetValue() == true then
			if filtrein == '' then
				filtrein = dlgVisuFiltrex:GetWindowName('filtrex'..i):GetValue();
			else
				filtrein = filtrein..','..dlgVisuFiltrex:GetWindowName('filtrex'..i):GetValue();
			end
		end
		if dlgVisuFiltrex:GetWindowName('chkexclure'..i):GetValue() == true then
			if filtreout == '' then
				filtreout = dlgVisuFiltrex:GetWindowName('filtrex'..i):GetValue();
			else
				filtreout = filtreout..','..dlgVisuFiltrex:GetWindowName('filtrex'..i):GetValue();
			end
		end
	end
	if filtrein ~= '' then
		AddRowEvenement_Matrice(colonne..'_in', filtrein);
	end
	if filtreout ~= '' then
		AddRowEvenement_Matrice(colonne..'_out', filtreout);
	end
	RempliTableauMatrice();
end

function OnSavedlgColonne()		-- lecture et écritue des variables pour les colonnes à imprimer (An, Comité etc.)
	--                           Colonne, Label, Align, Imprimer
	-- matrice.imprimerColonnes : 'Code_coureur,Code,center,1|Identite,Identité,left,1|Sexe,S.,center,1|An,An,center,4|Categ,Cat.,center,0|Nation,Nat.,center,0|Comite,CR,center,0|Club,Club,left,0|Groupe,Groupe,left,0,|Equipe,Equipe,left,0|Critere,Critère,left,0|Liste1,Liste,center,0|Liste2,Liste,center,0|Delta,Delta,center,0';
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle = 'imprimerColonnes' Or Cle Like 'comboListe%')";
	base:Query(cmd);
	matrice.imprimerColonnes = '';
	matrice.last_code_liste = nil; matrice.comboListe1 = nil;
	for i = 1, 14 do
		local separator = '|';
		if i == 1 then
			separator = '';
		end
		if dlgColonne:GetWindowName('chk12'):GetValue() == false or dlgColonne:GetWindowName('chk13'):GetValue() == false then
			dlgColonne:GetWindowName('chk14'):SetValue(false);
		end
		local chk = 0;
		if dlgColonne:GetWindowName('chk'..i):GetValue() == true then
			chk = 1;
		end
		local align = dlgColonne:GetWindowName('align'..i):GetValue();
		if align == '' then 
			align = 'center';
		end
		local chaine = colonnes[i].Colonne..','..dlgColonne:GetWindowName('label'..i):GetValue()..','..align..','..chk;
		matrice.imprimerColonnes = matrice.imprimerColonnes..separator..chaine;
	end
	AddRowEvenement_Matrice('imprimerColonnes', matrice.imprimerColonnes);
	AddRowEvenement_Matrice('comboListe0Classement', matrice.comboListe0Classement);
	local idxtypeclassement = nil;
	if dlgColonne:GetWindowName('chk12'):GetValue() == true then
		matrice.comboListe1 = dlgColonne:GetWindowName('comboListe1'):GetValue();
		matrice.comboListe1Classement = dlgColonne:GetWindowName('comboListe1Classement'):GetValue();
		AddRowEvenement_Matrice('comboListe1', matrice.comboListe1);
		AddRowEvenement_Matrice('comboListe1Classement', matrice.comboListe1Classement);
	end
	if dlgColonne:GetWindowName('chk13'):GetValue() == true then
		matrice.comboListe2 = dlgColonne:GetWindowName('comboListe2'):GetValue();
		matrice.comboListe2Classement = dlgColonne:GetWindowName('comboListe2Classement'):GetValue();
		AddRowEvenement_Matrice('comboListe2', matrice.comboListe2);
		AddRowEvenement_Matrice('comboListe2Classement', matrice.comboListe2Classement);
	end
	if dlgColonne:GetWindowName('chk12'):GetValue() == true or dlgColonne:GetWindowName('chk13'):GetValue() == true then
		matrice.comboListePrimaute = dlgColonne:GetWindowName('comboListePrimaute'):GetValue();
		AddRowEvenement_Matrice('comboListePrimaute', matrice.comboListePrimaute);
	end
end

function OnSavedlgColonne2()	-- lecture et ecriture des variables des colonnes à imprimer pour chaque course (Tps, Clt etc.)
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And (Cle Like 'imprimerBloc%' Or Cle Like 'imprimerCombiSaut%' or Cle Like 'numPenalisation%')";
	base:Query(cmd);
	local separator = '';
	matrice.imprimerBloc1 = '';
	matrice.imprimerBloc2 = '';
	matrice.imprimerCombiSaut = '';
	for i = 1, #colonnes1Course do
		if tMatrice_Courses:GetNbRows() >= 20 and i > 4 then
			dlgColonne2:GetWindowName('1chk'..i):SetValue(false)
		end
		local chaine1 = '';
		local chk1 = 0; 
		if dlgColonne2:GetWindowName('1chk'..i):GetValue() == true then
			chk1 = 1;
		end
		chaine1 = arColonnes1Course[i].Colonne..','..chk1..','..dlgColonne2:GetWindowName('1label'..i):GetValue();
		matrice.imprimerBloc1 = matrice.imprimerBloc1..separator..chaine1;
		separator = '|';
	end
	local separator = '';
	for i = 1, #colonnes2Course do
		local chaine2 = '';
		local chk2 = 0; 
		if tMatrice_Courses:GetNbRows() >= 20 and i > 4 then
			dlgColonne2:GetWindowName('2chk'..i):SetValue(false)
		end
		if dlgColonne2:GetWindowName('2chk'..i):GetValue() == true then
			chk2= 1;
		end
		chaine2 = arColonnes2Course[i].Colonne..','..chk2;
		matrice.imprimerBloc2 = matrice.imprimerBloc2..separator..chaine2;
		separator = '|';
	end
	local separator = '';
	for i = 1, #tColonnes3 do
		local chaine3 = '';
		local chk3 = 0;
		if dlgColonne2:GetWindowName('3chk'..i):GetValue() == true then
			chk3= 1;
		end
		chaine3 = colonnes3[i].Colonne..','..chk3;
		matrice.imprimerCombiSaut = matrice.imprimerCombiSaut..separator..chaine3;
		separator = '|';
	end
	matrice.numPenalisationSaut = tonumber(dlgColonne2:GetWindowName('numPenalisationSaut'):GetValue()) or 0;
	AddRowEvenement_Matrice('imprimerBloc1', matrice.imprimerBloc1);
	AddRowEvenement_Matrice('imprimerBloc2', matrice.imprimerBloc2);
	AddRowEvenement_Matrice('imprimerCombiSaut', matrice.imprimerCombiSaut);
	AddRowEvenement_Matrice('numPenalisationSaut', matrice.numPenalisationSaut);
end

function OnSavedlgColonne3(colonne, bolraz)	-- lecture et ecriture des variables des colonnes à imprimer 
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle = '"..colonne.."_align'";
	base:Query(cmd);
	local cle = colonne..'_align';
	if bolraz == true then
		for i = 1, 20 do
			dlgColonne3:GetWindowName('colonne'):SetValue('');
			dlgColonne3:GetWindowName('val'..i):SetValue('');
			dlgColonne3:GetWindowName('val'..i):Enable(false);
			dlgColonne3:GetWindowName('align'..i):SetValue('');
			dlgColonne3:GetWindowName('align'..i):Enable(false);
			matrice[cle] = nil;
		end
		return;
	end
	local align = ''; local chaine = nil;
	-- cle = 'AN_align'; chaine = 2003,right|2004,left
	for i = 1, 20 do
		local valeur = dlgColonne3:GetWindowName('val'..i):GetValue();	-- Ex : 2003
		local selalign = dlgColonne3:GetWindowName('align'..i):GetSelection();
		if valeur:len() > 0 then
			if selalign == 0 then
				align = 'left';
			elseif selalign == 1 then
				align = 'center';
			else
				align = 'right';
			end
			if selalign ~= 1 then
				if not chaine then
					chaine = valeur..','..align;				-- Ex : 2003,right
				else
					chaine = chaine..'|'..valeur..','..align;	--Ex : 2003,right|2002,left
				end
			end
		end
	end
	if chaine then
		AddRowEvenement_Matrice(cle, chaine);
		matrice[cle] = chaine;
	end
end

function OnSavedlgCourseMatrice(rowcourse, bolRAZ, bolNext)			-- lecture et écriture des variables pour le paramétrage spécifique d'une course.
	assert(rowcourse ~= nil);
	tMatrice_Courses:SetCell('Flag_param', rowcourse, '');
	local code_course = tMatrice_Courses:GetCellInt('Code', rowcourse);	
	local racine0 = "'["..code_course.."]%'";
	local racinecoureur0 = "'["..code_course.."]_ajouter%'";
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement..
		" And Cle Like "..racine0..
		" And Not Cle Like "..racinecoureur0;
	base:Query(cmd);
	local str = '['..code_course..'  -  '..tMatrice_Courses:GetCell('Code_discipline', rowcourse)..'  -  '..tMatrice_Courses:GetCellInt('Bloc', rowcourse)..']   '..tMatrice_Courses:GetCell('Nom', rowcourse);
	local tCleValeur = {};
	local racine0 = "["..code_course.."]_";
	if bolRAZ == true then
		matrice[racine0..'numBloc'] = nil;
		matrice[racine0..'comboPrendre'] = nil;
		matrice[racine0..'comboObligatoire'] = nil; 
		matrice[racine0..'comboSkip'] = nil; 
		matrice[racine0..'comboManche'] = nil; 
		matrice[racine0..'coefCourse'] = nil;
		matrice[racine0..'coefManche'] = nil;
		matrice[racine0..'comboGrille'] = nil;
		matrice[racine0..'etape'] = nil;
		if bolNext == true then
			matrice.bloc2 = false;
			for i = rowcourse + 1 , tMatrice_Courses:GetNbRows() -1 do
				local racine = "'["..tMatrice_Courses:GetCellInt('Code', i).."]%'";
				local racinecoureur = "'["..tMatrice_Courses:GetCellInt('Code', i).."]_ajouter%'";
				local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like "..racine.." And Not Cle Like "..racinecoureur;
				base:Query(cmd);
				local racine = "["..tMatrice_Courses:GetCellInt('Code', i).."]_";
				matrice[racine..'numBloc'] = nil;
				matrice[racine..'comboPrendre'] = nil;
				matrice[racine..'comboObligatoire'] = nil; 
				matrice[racine..'comboSkip'] = nil; 
				matrice[racine..'comboManche'] = nil; 
				matrice[racine..'coefCourse'] = nil;
				matrice[racine..'coefManche'] = nil;
				matrice[racine..'comboGrille'] = nil;;
				matrice[racine..'etape'] = nil;;
			end
		end
		OnAfficheCourses();
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):SetValue('');
		SetDatadlgConfiguration();
		SetEnableControldlgConfiguration();
		LitMatriceCourses(false);
		OnAfficheCourses(idxcoursestart);
		return;
	end
	local etape = tonumber(dlgVisuCoursex:GetWindowName('etape'):GetValue()) or 0;
	if etape > 0 then
		AddRowEvenement_Matrice(racine0..'etape', etape);
		table.insert(tCleValeur, {Cle = racine0..'etape', Valeur = etape});
	end
	local bloc = tonumber(dlgVisuCoursex:GetWindowName('numBloc'):GetValue());
	if bloc == 2 then
		AddRowEvenement_Matrice(racine0..'numBloc', 2);
		table.insert(tCleValeur, {Cle = racine0..'numBloc', Valeur = 2});
		matrice.bloc2 = true;
	end
	local obligatoire = dlgVisuCoursex:GetWindowName('comboObligatoire'):GetValue();
	if obligatoire == 'Oui' then
		AddRowEvenement_Matrice(racine0..'comboObligatoire', obligatoire);
		table.insert(tCleValeur, {Cle = racine0..'comboObligatoire', Valeur = obligatoire});
	end
	local skip = dlgVisuCoursex:GetWindowName('comboSkip'):GetValue();
	if skip == 'Oui' then
		AddRowEvenement_Matrice(racine0..'comboSkip', 'Oui');
		table.insert(tCleValeur, {Cle = racine0..'comboSkip', Valeur = 'Oui'});
	end
	local estmanche = dlgVisuCoursex:GetWindowName('comboManche'):GetValue();
	if estmanche == 'Oui' and tMatrice_Courses:GetCellInt('Nombre_de_manche', rowcourse) == 1 then
		local clef = racine0..'comboManche';
		AddRowEvenement_Matrice(clef, 'Oui');
		table.insert(tCleValeur, {Cle = racine0..'comboManche', Valeur = 'Oui'});
		dlgVisuCoursex:GetWindowName('coefCourse'):SetValue(0);
		AddRowEvenement_Matrice(racine0..'coefCourse', 0);
		table.insert(tCleValeur, {Cle = racine0..'coefCourse', Valeur = 0});
	end

	local coefcourse = tonumber(dlgVisuCoursex:GetWindowName('coefCourse'):GetValue()) or 0;
	if coefcourse > 0 and coefcourse ~= matrice['coefDefautCourseBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'coefCourse', coefcourse);
		table.insert(tCleValeur, {Cle = racine0..'coefCourse', Valeur = coefcourse});
	end
	local coefmanche = tonumber(dlgVisuCoursex:GetWindowName('coefManche'):GetValue()) or 0;
	if coefmanche > 0 and coefmanche ~= matrice['coefDefautMancheBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'coefManche', coefmanche);
		table.insert(tCleValeur, {Cle = racine0..'coefManche', Valeur = coefmanche});
	end
	local combogrille = dlgVisuCoursex:GetWindowName('comboGrille'):GetValue();
	if not string.find(combogrille, 'Grille de la matrice') and combogrille ~= matrice.comboGrille then
		AddRowEvenement_Matrice(racine0..'comboGrille', combogrille);
		table.insert(tCleValeur, {Cle = racine0..'comboGrille', Valeur = combogrille});
	end
	local prendre = dlgVisuCoursex:GetWindowName('comboPrendre'):GetValue();
	if prendre ~= 'Idem matrice' and prendre ~= matrice['comboPrendreBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'comboPrendre', prendre);
		table.insert(tCleValeur, {Cle = racine0..'comboPrendre', Valeur = prendre});
	end
	if bolRAZ == false and bolNext == true then	-- on applique les données à toutes les courses suivantes;
		for i = rowcourse +1 , tMatrice_Courses:GetNbRows() -1 do
			local racine = "'["..tMatrice_Courses:GetCellInt('Code', i).."]%'";
			local racinecoureur = "'["..tMatrice_Courses:GetCellInt('Code', i).."]_ajouter%'";
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like "..racine.." And Not Cle Like "..racinecoureur;
			base:Query(cmd);
			racine = "["..tMatrice_Courses:GetCellInt('Code', i).."]_";
			for i = 1, #tCleValeur do
				local cle = tCleValeur[i].Cle;
				local tCle = cle:Split('_');
				local new_cle = racine..tCle[2];
				local valeur = tCleValeur[i].Valeur;
				AddRowEvenement_Matrice(new_cle, valeur);
			end
		end
	end
	-- tMatrice_Courses:Snapshot('tMatrice_Courses.db3');
	LitMatriceCourses(false);
	if matrice.debug == true then
		adv.Alert("OnSavedlgCourseMatrice - Snapshot('tMatrice_Courses.db3')");
		tMatrice_Courses:Snapshot('tMatrice_Courses.db3');
	end
	OnAfficheCourses(idxcoursestart);
	-- SetDatadlgConfiguration();
	-- SetEnableControldlgConfiguration();
end

function TOTOOnSavedlgCourseMatrice2(rowcourse, bolRAZ, bolNext)			-- lecture et écriture des variables pour le paramétrage spécifique d'une course.
	assert(rowcourse ~= nil);
	tMatrice_Courses:SetCell('Flag_param', rowcourse, '');
	local code_course = tMatrice_Courses:GetCellInt('Code', rowcourse);	
	local racine0 = "'["..code_course.."]%'";
	local racinecoureur0 = "'["..code_course.."]_ajouter%'";
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement..
		" And Cle Like "..racine0..
		" And Not Cle Like "..racinecoureur0;
	base:Query(cmd);
	local str = '['..code_course..'  -  '..tMatrice_Courses:GetCell('Code_discipline', rowcourse)..'  -  '..tMatrice_Courses:GetCellInt('Bloc', rowcourse)..']   '..tMatrice_Courses:GetCell('Nom', rowcourse);
	local racine0 = "["..code_course.."]_";
	if bolRAZ == true then
		matrice[racine0..'numBloc'] = nil;
		matrice[racine0..'comboPrendre'] = nil;
		matrice[racine0..'comboObligatoire'] = nil; 
		matrice[racine0..'comboSkip'] = nil; 
		matrice[racine0..'coefCourse'] = nil;
		matrice[racine0..'coefManche'] = nil;
		matrice[racine0..'comboGrille'] = nil;
		matrice[racine0..'etape'] = nil;
		if bolNext == true then
			matrice.bloc2 = false;
			for i = rowcourse + 1 , tMatrice_Courses:GetNbRows() -1 do
				local racine = "'["..tMatrice_Courses:GetCellInt('Code', i).."]%'";
				local racinecoureur = "'["..tMatrice_Courses:GetCellInt('Code', i).."]_ajouter%'";
				local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like "..racine.." And Not Cle Like "..racinecoureur;
				base:Query(cmd);
				local racine = "["..tMatrice_Courses:GetCellInt('Code', i).."]_";
				matrice[racine..'numBloc'] = nil;
				matrice[racine..'comboPrendre'] = nil;
				matrice[racine..'comboObligatoire'] = nil; 
				matrice[racine..'comboSkip'] = nil; 
				matrice[racine..'comboManche'] = nil; 
				matrice[racine..'coefCourse'] = nil;
				matrice[racine..'coefManche'] = nil;
				matrice[racine..'comboGrille'] = nil;;
				matrice[racine..'etape'] = nil;;
			end
		end
		OnAfficheCourses();
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):SetValue('');
		SetDatadlgConfiguration();
		SetEnableControldlgConfiguration();
		LitMatriceCourses(false);
		OnAfficheCourses(idxcoursestart);
		return;
	end
	local etape = tonumber(dlgVisuCoursex:GetWindowName('etape'):GetValue()) or 0;
	if etape > 0 then
		tMatrice_Courses:SetCell('Etape', rowcourse, etape);
		AddRowEvenement_Matrice(racine0..'etape', etape);
	end
	local bloc = tonumber(dlgVisuCoursex:GetWindowName('numBloc'):GetValue());
	tMatrice_Courses:SetCell('Bloc', rowcourse, bloc);
	if bloc == 2 then
		matrice.bloc2 = true;
	end
	if matrice.course[(rowcourse+1)].bloc == 2 then
		AddRowEvenement_Matrice(racine0..'numBloc', 2);
	end
	local obligatoire = dlgVisuCoursex:GetWindowName('comboObligatoire'):GetValue();
	if obligatoire == 'Oui' then
		AddRowEvenement_Matrice(racine0..'comboObligatoire', 'Oui');
	end
	local skip = dlgVisuCoursex:GetWindowName('comboSkip'):GetValue();
	if skip == 'Oui' then
		AddRowEvenement_Matrice(racine0..'comboSkip', 'Oui');
	end
	local coefcourse = tonumber(dlgVisuCoursex:GetWindowName('coefCourse'):GetValue()) or 0;
	if coefcourse > 0 and coefcourse ~= matrice['coefDefautCourseBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'coefCourse', coefcourse);
	end
	local coefmanche = tonumber(dlgVisuCoursex:GetWindowName('coefManche'):GetValue()) or 0;
	if coefmanche > 0 and coefmanche ~= matrice['coefDefautMancheBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'coefManche', coefmanche);
	end
	local combogrille = dlgVisuCoursex:GetWindowName('comboGrille'):GetValue();
	if not string.find(combogrille, 'Grille de la matrice') and combogrille ~= matrice.comboGrille then
		AddRowEvenement_Matrice(racine0..'comboGrille', combogrille);
	end
	local prendre = dlgVisuCoursex:GetWindowName('comboPrendre'):GetValue();
	if prendre ~= 'Idem matrice' and prendre ~= matrice['comboPrendreBloc'..bloc] then
		AddRowEvenement_Matrice(racine0..'comboPrendre', prendre);
	end
	if bolRAZ == false and bolNext == true then	-- on applique les données à toutes les courses suivantes;
		for i = rowcourse +1 , tMatrice_Courses:GetNbRows() -1 do
			local racine = "'["..tMatrice_Courses:GetCellInt('Code', i).."]%'";
			local racinecoureur = "'["..tMatrice_Courses:GetCellInt('Code', i).."]_ajouter%'";
			local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like "..racine.." And Not Cle Like "..racinecoureur;
			base:Query(cmd);
			racine = "["..tMatrice_Courses:GetCellInt('Code', i).."]_";
			matrice[racine..'numBloc'] = nil;
			matrice[racine..'comboPrendre'] = nil;
			matrice[racine..'comboObligatoire'] = nil; 
			matrice[racine..'comboSkip'] = nil; 
			matrice[racine..'coefCourse'] = nil;
			matrice[racine..'coefManche'] = nil;
			matrice[racine..'comboGrille'] = nil;
			if bloc > 1 then
				tMatrice_Courses:SetCell('Flag_param', i, '* ');
				AddRowEvenement_Matrice(racine..'numBloc', 2);
				-- matrice.course[(i+1)].existe_param = true;
			end
			if dlgVisuCoursex:GetWindowName('comboObligatoire'):GetValue() == 'Oui' then
				tMatrice_Courses:SetCell('Flag_param', i, '* ');
				AddRowEvenement_Matrice(racine..'comboObligatoire', 'Oui');
				-- matrice.course[(i+1)].existe_param = true;
			end
			if dlgVisuCoursex:GetWindowName('comboSkip'):GetValue() == 'Oui' then
				tMatrice_Courses:SetCell('Flag_param', i, '* ');
				tMatrice_Courses:SetCell('Skip', i, 1);
				AddRowEvenement_Matrice(racine..'comboSkip', 'Oui');
				-- matrice.course[(i+1)].existe_param = true;
			end
			if string.find(matrice.comboTypePoint, 'place') then
				if coefcourse > 0 and coefcourse ~= matrice['coefDefautCourseBloc'..bloc] then
					tMatrice_Courses:SetCell('Flag_param', i, '* ');
					AddRowEvenement_Matrice(racine..'coefCourse', coefcourse);
					-- matrice.course[(i+1)].existe_param = true;
				end
				if coefmanche > 0 and coefmanche ~= matrice['coefDefautMancheBloc'..bloc] then
					tMatrice_Courses:SetCell('Flag_param', i, '* ');
					AddRowEvenement_Matrice(racine..'coefManche', coefmanche);
					-- matrice.course[(i+1)].existe_param = true;
				end
				if not string.find(combogrille, 'Grille de la matrice') and combogrille ~= matrice.comboGrille then
					tMatrice_Courses:SetCell('Flag_param', i, '* ');
					AddRowEvenement_Matrice(racine..'comboGrille', combogrille);
					-- matrice.course[(i+1)].existe_param = true;
				end
			end
			if prendre ~= 'Idem matrice' and prendre ~= matrice['comboPrendreBloc'..bloc] then
				tMatrice_Courses:SetCell('Flag_param', i, '* ');
				AddRowEvenement_Matrice(racine..'comboPrendre', prendre);
				-- matrice.course[(i+1)].existe_param = true;
			end
		end
	end
	-- tMatrice_Courses:Snapshot('tMatrice_Courses.db3');
	LitMatriceCourses(false);
	if matrice.debug == true then
		adv.Alert("OnSavedlgCourseMatrice - Snapshot('tMatrice_Courses.db3')");
		tMatrice_Courses:Snapshot('tMatrice_Courses.db3');
	end
	OnAfficheCourses(idxcoursestart);
	SetDatadlgConfiguration();
	SetEnableControldlgConfiguration();
end


function OnAfficheCourses(idxcoursestart)
	if not idxcoursestart then
		idxcoursestart = 0;
	end
	if not matrice.Evenement_selection or matrice.Evenement_selection:len() == 0 then
		app.GetAuiFrame():MessageBox(
			"Vous devez ajouter des courses pour aller plus loin !!", 
			"Attention",
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING);
		return false;
	end
	local idxlu = idxcoursestart;
	for idx = 0, 19 do
		dlgCourses:GetWindowName('chk'..idx):SetValue(false);
		if idxlu > tMatrice_Courses:GetNbRows() -1 then
			dlgCourses:GetWindowName('date'..idx):SetValue('');
			dlgCourses:GetWindowName('codex'..idx):SetValue('');
			dlgCourses:GetWindowName('evenement'..idx):SetValue('');
			dlgCourses:GetWindowName('station'..idx):SetValue('');
			dlgCourses:GetWindowName('chk'..idx):Enable(false);
			dlgCourses:GetWindowName('chk'..idx):SetLabel('');
		else
			matrice.course[(idxlu+1)].code = tMatrice_Courses:GetCellInt('Code', idxlu)
			table.insert(matrice.courselue, idxlu);
			dlgCourses:GetWindowName('chk'..idx):Enable(true);
			dlgCourses:GetWindowName('chk'..idx):SetLabel((idxlu + 1)..'  ');
			dlgCourses:GetWindowName('date'..idx):SetValue(tMatrice_Courses:GetCell('Date_epreuve', idxlu));
			dlgCourses:GetWindowName('codex'..idx):SetValue(tMatrice_Courses:GetCell('Codex', idxlu));
			dlgCourses:GetWindowName('station'..idx):SetValue(tMatrice_Courses:GetCell('Station', idxlu));
			local str = tMatrice_Courses:GetCell('Flag_param', idx)..'['..tMatrice_Courses:GetCell('Code', idxlu)..'  -  '..tMatrice_Courses:GetCell('Code_discipline', idxlu)..'  -  '..tMatrice_Courses:GetCellInt('Bloc', idxlu)..'  -  '..tMatrice_Courses:GetCell('Etape', idxlu)..']   '..tMatrice_Courses:GetCell('Nom', idxlu);
			dlgCourses:GetWindowName('evenement'..idx):SetValue(str);
		end
		idxlu = idxlu + 1;
	end
end

function AffichedlgCourses()	-- affichage des courses contenues dans matrice.Evenement_selection avec prise en compte d'un éventuel paramétrage spécifique des courses.
	dlgCourses = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Voir les courses du Challenge - Combiné -  il y a actuellement '..tMatrice_Courses:GetNbRows()..' course(s) dans la matrice', 
		icon='./res/32x32_ffs.png'
		});
	
	dlgCourses:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'voirlescourses' 		-- Facultatif si le node_name est unique ...
	});

	-- Toolbar 
	local tbvoirlescourses = dlgCourses:GetWindowName('tbvoirlescourses');
	tbvoirlescourses:AddStretchableSpace();
	local btnRetour = tbvoirlescourses:AddTool("Retour", "./res/32x32_exit.png");
	tbvoirlescourses:AddSeparator();
	local btnSuite = tbvoirlescourses:AddTool("Suite", "./res/vpe32x32_page_next.png");
	tbvoirlescourses:AddSeparator();
	local btnRAZParam = tbvoirlescourses:AddTool("RAZ des paramètres spécifiques", "./res/32x32_clear.png");
	if tMatrice_Courses and tMatrice_Courses:GetNbRows() > 15 then
		tbvoirlescourses:EnableTool(btnSuite:GetId(), true);
	else
		tbvoirlescourses:EnableTool(btnSuite:GetId(), false);
	end
	tbvoirlescourses:AddStretchableSpace();

	tbvoirlescourses:Realize();
	
	-- Lecture des courses de Evenement_selection = tMatrice_Courses et initialisation des checkbox
	matrice.courselue = {};
	if matrice.debug == true then
		adv.Alert("AffichedlgCourses - Snapshot('tMatrice_Courses.db3')");
		tMatrice_Courses:Snapshot('tMatrice_Courses.db3');
	end
	OnAfficheCourses(idxcoursestart);
	-- Bind
	tbvoirlescourses:Bind(eventType.MENU, function(evt) dlgCourses:EndModal(idButton.CANCEL) end, btnRetour);
	for i = 0, 19 do
		dlgCourses:Bind(eventType.CHECKBOX, 
			function(evt) 
				if dlgCourses:GetWindowName('chk'..i):GetValue() == true then
					dlgCourses:GetWindowName('chk'..i):SetValue(false);
					AffichedlgVisuCoursex(matrice.courselue[i+1]);
				end
			end,
			dlgCourses:GetWindowName('chk'..i));
	end
	tbvoirlescourses:Bind(eventType.MENU, 
			function(evt)
				if tbvoirlescourses:MessageBox(
					"Voulez vous effacer toutes les données spécifiques\npour toutes les courses de la matrice ?", 
					"Confirmation !!!",
					msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
					) ~= msgBoxStyle.YES then
						return;
				end
				local cmd = 'Delete From Evenement_Matrice Where Code_evenement = '..matrice.code_evenement..' And Cle Like "[%"';
				base:Query(cmd);
				tMatrice_Courses:RemoveAllRows();
				LitMatriceCourses(true);
				OnAfficheCourses(idxcoursestart);
				adv.Alert('avant dlgCourses:EndModal()');
				dlgCourses:EndModal();
			end
			, btnRAZParam);
	tbvoirlescourses:Bind(eventType.MENU, 
			function(evt)
				idxcoursestart = idxcoursestart + 20;
				if idxcoursestart > tMatrice_Courses:GetNbRows() -1 then
					idxcoursestart = 0;
				end
				OnAfficheCourses(idxcoursestart);
			end
			, btnSuite);
	dlgCourses:Fit();
	dlgCourses:ShowModal();
end

function OnSaveAjouterCoureurs(code)	-- sauvegarde du paramétrage quand on veut donner des points à coureur absent sur une course
	local code_course = code;
	local racine = "'["..code_course.."]_ajouter|%'";
	local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement.." And Cle Like "..racine;
	base:Query(cmd);
	cle = '['..code_course..']_ajouter|';
	for i = 0, 14 do
		local code_coureur = dlgAjouterCoureur:GetWindowName('code'..i):GetValue();
		local points = tonumber(dlgAjouterCoureur:GetWindowName('xpoints'..i):GetValue()) or -1;
		if points >= 0 then
			AddRowEvenement_Matrice(cle..code_coureur, points);
		end
	end
end
	
function OnAjouterCoureur(rowcourse)							-- boîte de dialogue pour donner des points à un coureur absent sur une course
	local code_course = matrice.course[(rowcourse+1)].code;		-- ce coureur doit être inscrit à postériori sans dossard dans la course en question
	dlgAjouterCoureur = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Ajout de coureurs absents sur la course n° '..code_course,
		icon='./res/32x32_ffs.png'
		});
	
	dlgAjouterCoureur:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'ajoutercoureurs' 		-- Facultatif si le node_name est unique ...
	});

	-- Toolbar 
	
	local tbajoutercoureurs = dlgAjouterCoureur:GetWindowName('tbajoutercoureurs');
	tbajoutercoureurs:AddStretchableSpace();
	local btnValider = tbajoutercoureurs:AddTool("Valider", "./res/vpe32x32_save.png");
	tbajoutercoureurs:AddSeparator();
	local btnRetour = tbajoutercoureurs:AddTool("Retour", "./res/32x32_exit.png");
	tbajoutercoureurs:AddSeparator();
	local btnEffacer = tbajoutercoureurs:AddTool("Effacer", "./res/32x32_clear.png");
	tbajoutercoureurs:AddStretchableSpace();
	tbajoutercoureurs:Realize();
	-- Lecture des coureurs sans dossards de la table Resultat
	-- ex: matrice[[1506]_ajouter|FIS6191024]
	for i = 0, 14 do
		if i <= tResultat:GetNbRows() -1 then
			local code_coureur = tResultat:GetCell('Code_coureur', i)
			dlgAjouterCoureur:GetWindowName('code'..i):SetValue(code_coureur);
			dlgAjouterCoureur:GetWindowName('identite'..i):SetValue(tResultat:GetCell('Nom', i)..' '..tResultat:GetCell('Prenom', i));
			if ajouter[(rowcourse+1)][code_coureur] then
				dlgAjouterCoureur:GetWindowName('xpoints'..i):SetValue(ajouter[(rowcourse+1)][code_coureur].Pts);
			end
		end
	end
	-- Bind
	tbajoutercoureurs:Bind(eventType.MENU, function(evt) dlgAjouterCoureur:EndModal(idButton.CANCEL) end, btnRetour);
	dlgAjouterCoureur:Bind(eventType.TIMER, OnTimer, matrice.timer);
	tbajoutercoureurs:Bind(eventType.MENU, 
		function(evt)
			if dlgAjouterCoureur:MessageBox(
				"Voulez-vous effacer tous les coureurs ajoutés à cette course ?", 
				"Effacer les coureurs",
				msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
				) == msgBoxStyle.YES then
					local racine = "'["..code_course.."]_ajouter%'";
					local cmd = "Delete From Evenement_Matrice Where Code_evenement = "..matrice.code_evenement..' And Cle Like '..racine;
					base:Query(cmd);
				matrice.dialog = dlgAjouterCoureur;
				matrice.timer:Start(600);	-- Temps de scrutation de 0,5 secondes
				TimerDialogInit();
				matrice.action = 'close';
			end
		end
		, btnEffacer);
	tbajoutercoureurs:Bind(eventType.MENU, 
		function(evt)
			matrice.dialog = dlgAjouterCoureur;
			matrice.timer:Start(600);	-- Temps de scrutation de 0,5 secondes
			matrice.action = 'nada';
			dlgAjouterCoureur:Bind(eventType.TIMER, OnTimer, matrice.timer);
			TimerDialogInit();
			OnSaveAjouterCoureurs(code_course);
			matrice.action = 'close';
		end
		, btnValider);
			
	dlgAjouterCoureur:ShowModal();
end

function AfficheCoefCoursex(rowcourse)	-- affiche les valeurs dans les contrôles de la boite de dialogue dlgVisuCoursex 
	local bloc = tMatrice_Courses:GetCellInt('Bloc', rowcourse);
	local strcoefcourse = 'Idem défaut';
	local strcoefmanche = 'Idem défaut';
	matrice.course[(rowcourse+1)].coef_course = tMatrice_Courses:GetCellInt('Coef_course', rowcourse);
	matrice.course[(rowcourse+1)].coef_manche = tMatrice_Courses:GetCellInt('Coef_manche', rowcourse);
	if matrice.course[(rowcourse+1)].coef_course ~= matrice['coefDefautCourseBloc'..bloc] then
		strcoefcourse = matrice.course[(rowcourse+1)].coef_course;
	end
	if matrice.course[(rowcourse+1)].coef_manche ~= matrice['coefDefautMancheBloc'..bloc] then
		strcoefmanche = matrice.course[(rowcourse+1)].coef_manche;
	end
	dlgVisuCoursex:GetWindowName('coefCourse'):SetValue(strcoefcourse);
	dlgVisuCoursex:GetWindowName('coefManche'):SetValue(strcoefmanche);
end

function AffichedlgVisuCoursex(rowcourse)	-- affichage du paramétrage de la course. Si aucun paramétrage spécifique est défini, les paramètres standards de la matrice sont affichés.
	dlgVisuCoursex = wnd.CreateDialog(
		{
		width = matrice.dlgPosit.width,
		height = matrice.dlgPosit.height,
		style=wndStyle.RESIZE_BORDER+wndStyle.CAPTION+wndStyle.CLOSE_BOX,
		x = matrice.dlgPosit.x,
		y = matrice.dlgPosit.y,
		label='Configuration des paramètres de la course n°'..tMatrice_Courses:GetCellInt('Code', rowcourse), 
		});
		icon='./res/32x32_ffs.png'
	
	dlgVisuCoursex:LoadTemplateXML({ 
		xml = './challenge/matrice.xml', 	-- Obligatoire
		node_name = 'root/panel', 			-- Obligatoire
		node_attr = 'name', 				-- Facultatif si le node_name est unique ...
		node_value = 'coursex' 		-- Facultatif si le node_name est unique ...
	});

	-- local racine = "["..tMatrice_Courses:GetCell('Code', rowcourse).."]_";
	dlgVisuCoursex:GetWindowName('numBloc'):Append('1');		
	dlgVisuCoursex:GetWindowName('numBloc'):Append('2');		
	dlgVisuCoursex:GetWindowName('comboObligatoire'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgVisuCoursex:GetWindowName('comboSkip'):SetTable(tOuiNon, 'Choix', 'Choix');
	dlgVisuCoursex:GetWindowName('comboManche'):SetTable(tOuiNon, 'Choix', 'Choix');
	BuildGrilles_Point_Place();	
	dlgVisuCoursex:GetWindowName('comboGrille'):Append("Grille de la matrice");
	for i = 0, tGrille_Point_Place:GetNbRows() -1 do
		dlgVisuCoursex:GetWindowName('comboGrille'):Append(tGrille_Point_Place:GetCell("Libelle", i));
	end
	dlgVisuCoursex:GetWindowName('comboPrendre'):Clear();
	-- 1.Classement général"
	-- 2.Classement à la manche"
	-- 3.Idem plus le classement général"
	-- 4.Général PLUS meilleure manche"
	-- 5.Général OU meilleure manche"
	-- 6.Deux meilleures manches sur x"
	-- 7.Deux meilleures manches sur x"
	if string.find(matrice.comboPrendreBloc1, '3%.') then
		dlgVisuCoursex:GetWindowName('numBloc'):Enable(false);
	end
	dlgVisuCoursex:GetWindowName('comboPrendre'):Append("Idem matrice");
	dlgVisuCoursex:GetWindowName('comboPrendre'):Append("1.Classement général");
	dlgVisuCoursex:GetWindowName('comboPrendre'):Append("2.Classement à la manche");
	dlgVisuCoursex:GetWindowName('comboPrendre'):Append("3.Idem plus le classement général");
	if string.find(matrice.comboTypePoint, 'place') then
		dlgVisuCoursex:GetWindowName('comboPrendre'):Append("4.Général PLUS meilleure manche");
		dlgVisuCoursex:GetWindowName('comboPrendre'):Append("5.Général OU meilleure manche");
		if tMatrice_Courses:GetCellInt('Nombre_de_manche', rowcourse) > 1 then
			dlgVisuCoursex:GetWindowName('comboPrendre'):Append("6.Deux meilleures manches sur x");
		end
	end
	
	if matrice.numTypeCritere < 3 then 
		dlgVisuCoursex:GetWindowName('comboManche'):Enable(false);
	else
		dlgVisuCoursex:GetWindowName('comboManche'):Enable(true);
	end

	-- affectation des variables

	dlgVisuCoursex:GetWindowName('titre'):SetValue(tMatrice_Courses:GetCell('Nom', rowcourse));
	dlgVisuCoursex:GetWindowName('date'):SetValue(tMatrice_Courses:GetCell('Date_epreuve', rowcourse));
	dlgVisuCoursex:GetWindowName('station'):SetValue(tMatrice_Courses:GetCell('Station', rowcourse));
	dlgVisuCoursex:GetWindowName('discipline'):SetValue(tMatrice_Courses:GetCell('Code_discipline', rowcourse));
	if tMatrice_Courses:GetCellInt('Obligatoire', rowcourse) == 0 then
		dlgVisuCoursex:GetWindowName('comboObligatoire'):SetValue('Non');
	else
		dlgVisuCoursex:GetWindowName('comboObligatoire'):SetValue('Oui');
	end
	if tMatrice_Courses:GetCellInt('Skip', rowcourse) == 0 then
		dlgVisuCoursex:GetWindowName('comboSkip'):SetValue('Non');
	else
		dlgVisuCoursex:GetWindowName('comboSkip'):SetValue('Oui');
	end
	dlgVisuCoursex:GetWindowName('comboManche'):SetValue(tMatrice_Courses:GetCell('Manche', rowcourse));
	dlgVisuCoursex:GetWindowName('numBloc'):SetValue(tMatrice_Courses:GetCellInt('Bloc', rowcourse));
	dlgVisuCoursex:GetWindowName('etape'):SetValue(tMatrice_Courses:GetCellInt('Etape', rowcourse));
	if tMatrice_Courses:GetCell('Grille', rowcourse) == matrice.comboGrille then
		dlgVisuCoursex:GetWindowName('comboGrille'):SetSelection(0);
	else
		dlgVisuCoursex:GetWindowName('comboGrille'):SetValue(tMatrice_Courses:GetCell('Grille', rowcourse));
	end
	if tMatrice_Courses:GetCell('Prendre', rowcourse) == matrice['comboPrendreBloc'..tMatrice_Courses:GetCellInt('Bloc', rowcourse)] then
		dlgVisuCoursex:GetWindowName('comboPrendre'):SetSelection(0);
	else
		dlgVisuCoursex:GetWindowName('comboPrendre'):SetValue(tMatrice_Courses:GetCell('Prendre', rowcourse));
	end
	AfficheCoefCoursex(rowcourse);
	-- Toolbar 
	local tbcoursex = dlgVisuCoursex:GetWindowName('tbcoursex');
	tbcoursex:AddStretchableSpace();
	local btnSaveEdit = tbcoursex:AddTool("Enregistrer", "./res/vpe32x32_save.png");
	tbcoursex:AddSeparator();
	local btnAjouterCoureurs = tbcoursex:AddTool("Rajouter des coureurs", "./res/32x32_list_add.png");
	tbcoursex:AddSeparator();
	local btnRAZ = tbcoursex:AddTool("RAZ des données spécifiques", "./res/32x32_clear.png");
	tbcoursex:AddSeparator();
	local btnClose = tbcoursex:AddTool("Retour", "./res/32x32_exit.png");
	tbcoursex:AddStretchableSpace();
	tbcoursex:Realize();
	
	-- Bind
	dlgVisuCoursex:Bind(eventType.COMBOBOX, 
			function(evt)
				OnChangecomboBloc(rowcourse)
			end, dlgVisuCoursex:GetWindowName('numBloc'));
	tbcoursex:Bind(eventType.MENU, function(evt) dlgVisuCoursex:EndModal(idButton.CANCEL) end, btnClose);
	tbcoursex:Bind(eventType.MENU, 
			function(evt)
				dlgVisuCoursex:Bind(eventType.TIMER, OnTimer, matrice.timer);
				if dlgVisuCoursex:MessageBox(
					"Voulez-vous appliquer les changements à toutes les courses suivantes ?", 
					"Sauvegarde des données !!!",
					msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
					) == msgBoxStyle.YES then
						matrice.dialog = dlgVisuCoursex;
						matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
						matrice.action = 'nada';
						TimerDialogInit();
						OnSavedlgCourseMatrice(rowcourse, false, true);
						matrice.action = 'close';
				else
					matrice.dialog = dlgVisuCoursex;
					matrice.timer:Start(600);	-- Temps de scrutation de 1,5 secondes
					matrice.action = 'nada';
					TimerDialogInit();
					OnSavedlgCourseMatrice(rowcourse, false, false);
					matrice.action = 'close';
				end
			end, btnSaveEdit);
	tbcoursex:Bind(eventType.MENU, 
		function(evt)
			cmd = 'Select * From Resultat Where Code_evenement = '..matrice.course[rowcourse+1].code.." And Dossard Is Null";
			tResultat = base:TableLoad(cmd);
			if tResultat:GetNbRows() > 0 then
				OnAjouterCoureur(rowcourse);
			else
				dlgVisuCoursex:MessageBox(
					"Aucun coureur ne peut être ajouté dans cette course !!!\nVous devez l'inscrire SANS DOSSARD dans les concurrents.", 
					"Attention !!!",
					msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
					);
				dlgVisuCoursex:EndModal(idButton.KO);
			end
		end
		, btnAjouterCoureurs);
	tbcoursex:Bind(eventType.MENU, 
		function(evt)
				if dlgVisuCoursex:MessageBox(
					"Voulez vous effacer toutes les données spécifiques\nenregistrées pour cette course ?", 
					"Confirmation !!!",
					msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
					) ~= msgBoxStyle.YES then
						return;
				end
				if dlgVisuCoursex:MessageBox(
					"Voulez-vous également supprimer les données spécifiques de toutes les courses suivantes ?", 
					"Confirmation !!!",
					msgBoxStyle.YES_NO + msgBoxStyle.NO_DEFAULT + msgBoxStyle.ICON_INFORMATION
					) == msgBoxStyle.YES then
						OnSavedlgCourseMatrice(rowcourse, true, true);
				else
					OnSavedlgCourseMatrice(rowcourse, true, false);
				end
				dlgVisuCoursex:EndModal(idButton.OK)
		end
		, btnRAZ);
	dlgVisuCoursex:Fit();
	dlgVisuCoursex:ShowModal();
end

function OnSavedlgConfiguration()	-- sauvegarde des paramètres de la matrice.
	-- suppression de tous les enregistrements présents dans la table Evenement_Matrice sauf les [code et critere;
	-- récupération de la valeur de Evenement_selection, suppression de toutes les valeurs et création de la totalité des valeurs
	-- relecture des variables de Evenement_Matrice pour recréer les variables du tableau associatif matrice{}
	matrice.comboEntite = dlgConfig:GetWindowName('comboEntite'):GetValue();
	matrice.comboActivite = dlgConfig:GetWindowName('comboActivite'):GetValue();
	matrice.comboSexe = dlgConfig:GetWindowName('comboSexe'):GetValue();
	matrice.comboGarderInfQuota = dlgConfig:GetWindowName('comboGarderInfQuota'):GetValue();
	matrice.numDepartMini = tonumber(dlgConfig:GetWindowName('numDepartMini'):GetValue()) or 0;
	matrice.comboAbdDsq = dlgConfig:GetWindowName('comboAbdDsq'):GetValue();
	matrice.comboTpsDuDernier = dlgConfig:GetWindowName('comboTpsDuDernier'):GetValue();
	matrice.numMalusAbdDsq = nil;
	matrice.numMalusAbs = nil;
	if dlgConfig:GetWindowName('comboTpsDuDernier') then
		matrice.numMalusAbdDsq = tonumber(dlgConfig:GetWindowName('comboTpsDuDernier'):GetValue()) or 0;
		matrice.numMalusAbs =  tonumber(dlgConfig:GetWindowName('numMalusAbs'):GetValue()) or 0;
	end
	matrice.comboResultatPar = dlgConfig:GetWindowName('comboResultatPar'):GetValue();
	matrice.comboTriSortie = dlgConfig:GetWindowName('comboTriSortie'):GetValue();
	matrice.comboPresentationCourses = dlgConfig:GetWindowName('comboPresentationCourses'):GetValue();
	matrice.comboOrientation = dlgConfig:GetWindowName('comboOrientation'):GetValue();
	matrice.numArretCalculApres = dlgConfig:GetWindowName('numArretCalculApres'):GetSelection();

	matrice.comboTypePoint = dlgConfig:GetWindowName('comboTypePoint'):GetValue();
	matrice.comboGrille = nil;
	matrice.numPtsPresence = nil;
	matrice.numMinimumArrivee = nil;
	matrice.coefReduction = nil;
	if matrice.comboTypePoint == 'Points place' then
		matrice.comboGrille = dlgConfig:GetWindowName('comboGrille'):GetValue();
		matrice.numPtsPresence = dlgConfig:GetWindowName('numPtsPresence'):GetSelection();
		matrice.numMinimumArrivee = tonumber(dlgConfig:GetWindowName('numPtsPresence'):GetValue()) or 0;
		matrice.coefReduction =	tonumber(dlgConfig:GetWindowName('coefReduction'):GetValue()) or 0;
		matrice.coefDefautCourseBloc1 =	tonumber(dlgConfig:GetWindowName('coefDefautCourseBloc1'):GetValue()) or 100;
		matrice.coefDefautMancheBloc1 =	tonumber(dlgConfig:GetWindowName('coefDefautMancheBloc1'):GetValue()) or 100;
		matrice.coefPourcentageMaxiBloc1 =	tonumber(dlgConfig:GetWindowName('coefPourcentageMaxiBloc1'):GetValue()) or 100;
	else
		dlgConfig:GetWindowName('comboGarderInfQuota'):SetValue('Oui');
		dlgConfig:GetWindowName('coefDefautCourseBloc1'):SetValue(100);
		dlgConfig:GetWindowName('coefDefautMancheBloc1'):SetValue(100);
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc1'):SetValue(0);	
		matrice.comboGarderInfQuota = 'Oui';
		matrice.coefDefautCourseBloc1 =	100;
		matrice.coefDefautMancheBloc1 =	100;
		matrice.coefPourcentageMaxiBloc1 =	0;
	end
	matrice.numPtsMini = tonumber(dlgConfig:GetWindowName('numPtsMini'):GetValue()) or 0;
	matrice.numPtsMaxi = tonumber(dlgConfig:GetWindowName('numPtsMaxi'):GetValue()) or 0;
	matrice.numEtapeMini = tonumber(dlgConfig:GetWindowName('numEtapeMini'):GetValue()) or 0;
	matrice.comboPrendreBloc1 = dlgConfig:GetWindowName('comboPrendreBloc1'):GetValue();
	
	if matrice.bloc2 then
		matrice.comboPrendreBloc2 = dlgConfig:GetWindowName('comboPrendreBloc2'):GetValue();
		matrice.coefDefautCourseBloc2 = tonumber(dlgConfig:GetWindowName('coefDefautCourseBloc2'):GetValue()) or 0;
		matrice.coefDefautMancheBloc2 = tonumber(dlgConfig:GetWindowName('coefDefautMancheBloc2'):GetValue()) or 0;
		matrice.coefPourcentageMaxiBloc2 = tonumber(dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):GetValue()) or 0;
	end
	local cmd = "DELETE FROM Evenement_Matrice WHERE Code_evenement = "..matrice.code_evenement..
			' AND Cle IN("comboEntite","comboActivite","comboSexe","comboGarderInfQuota","numDepartMini","comboAbdDsq",'..
			' "comboTpsDuDernier","numMalusAbdDsq","numMalusAbs","comboResultatPar","comboTriSortie",'..
			' "comboPresentationCourses","comboOrientation","numArretCalculApres","comboTypePoint","comboGrille",'..
			' "numPtsPresence","numMinimumArrivee","coefReduction","numPtsMini","numPtsMaxi","numEtapeMini",'..
			' "comboPrendreBloc1","comboPrendreBloc2","coefDefautCourseBloc1","coefDefautCourseBloc2","coefDefautMancheBloc1","coefDefautMancheBloc2",'..
			' "coefPourcentageMaxiBloc1","coefPourcentageMaxiBloc2","Evenement_selection","Evenement_support","XML")';	
	base:Query(cmd);
	
	AddRowEvenement_Matrice('Evenement_selection', matrice.Evenement_selection);
	AddRowEvenement_Matrice('Evenement_support', matrice.Evenement_support);
	AddRowEvenement_Matrice('XML', 'matrice.xml');
	AddRowEvenement_Matrice('comboEntite', matrice.comboEntite);
	AddRowEvenement_Matrice('comboActivite', matrice.comboActivite);
	AddRowEvenement_Matrice('Saison', matrice.Saison);
	AddRowEvenement_Matrice('comboSexe', matrice.comboSexe);
	AddRowEvenement_Matrice('comboAbdDsq', matrice.comboAbdDsq);
	AddRowEvenement_Matrice('comboResultatPar', matrice.comboResultatPar);
	AddRowEvenement_Matrice('comboGarderInfQuota', matrice.comboGarderInfQuota);
	AddRowEvenement_Matrice('comboTypePoint', matrice.comboTypePoint);
	AddRowEvenement_Matrice('comboPrendreBloc1', matrice.comboPrendreBloc1);
	
	if matrice.bloc2 then
		AddRowEvenement_Matrice('comboPrendreBloc2', matrice.comboPrendreBloc2);
	end
	if string.find(matrice.comboTypePoint, 'place') then
		AddRowEvenement_Matrice('comboGrille', matrice.comboGrille);
		AddRowEvenement_Matrice('numPtsPresence', matrice.numPtsPresence);
		AddRowEvenement_Matrice('coefDefautCourseBloc1', matrice.coefDefautCourseBloc1);
		AddRowEvenement_Matrice('coefDefautMancheBloc1', matrice.coefDefautMancheBloc1);
		AddRowEvenement_Matrice('coefPourcentageMaxiBloc1', matrice.coefPourcentageMaxiBloc1);
		AddRowEvenement_Matrice('coefDefautCourseBloc2', matrice.coefDefautCourseBloc2);
		AddRowEvenement_Matrice('coefDefautMancheBloc2', matrice.coefDefautMancheBloc2);
		AddRowEvenement_Matrice('coefPourcentageMaxiBloc2', matrice.coefPourcentageMaxiBloc2);
		local cmd = "Update Epreuve Set Code_discipline = 'CHA' Where Code_evenement = "..matrice.code_evenement.." And Code_epreuve = 1";
		base:Query(cmd);
	else
		local cmd = "Update Epreuve Set Code_discipline = 'CMB' Where Code_evenement = "..matrice.code_evenement.." And Code_epreuve = 1";
		base:Query(cmd);
	end
	if matrice.numPtsMini > 0 then
		AddRowEvenement_Matrice('numPtsMini', matrice.numPtsMini);
	end
	if matrice.numEtapeMini > 0 then
		AddRowEvenement_Matrice('numEtapeMini', matrice.numEtapeMini);
	end
	if matrice.numPtsMaxi > 0 and matrice.numPtsMaxi < 9999 then
		AddRowEvenement_Matrice('numPtsMaxi', matrice.numPtsMaxi);
	end
	if matrice.numDepartMini > 0 then
		matrice.numDepartMini = math.min(matrice.numDepartMini,tMatrice_Courses:GetNbRows());
		dlgConfig:GetWindowName('numDepartMini'):SetValue(matrice.numDepartMini);
		AddRowEvenement_Matrice('numDepartMini', matrice.numDepartMini);
	end
	AddRowEvenement_Matrice('numMinimumArrivee', matrice.numMinimumArrivee);
	AddRowEvenement_Matrice('coefReduction', matrice.coefReduction);
	AddRowEvenement_Matrice('comboTriSortie', matrice.comboTriSortie);
	AddRowEvenement_Matrice('comboTpsDuDernier', matrice.comboTpsDuDernier);
	AddRowEvenement_Matrice('comboOrientation', matrice.comboOrientation);
	AddRowEvenement_Matrice('comboPresentationCourses', matrice.comboPresentationCourses);
	AddRowEvenement_Matrice('numArretCalculApres', matrice.numArretCalculApres);
	AddRowEvenement_Matrice('numMalusAbdDsq', matrice.numMalusAbdDsq);
	AddRowEvenement_Matrice('numMalusAbs', matrice.numMalusAbs);
	matrice.ErreurMessage = 'Veuillez renseigner les données manquantes : ';
	matrice.OK = ControleData();
	if matrice.OK ~= true then
		dlgConfig:MessageBox(
					matrice.ErreurMessage,
					"Erreurs à corriger : ", 
					msgBoxStyle.OK + msgBoxStyle.ICON_INFORMATION
					) 
	end
	LitMatrice();
	if matrice.comboTypePoint == 'place' then
		cmd = "Update Evenement Set Code_saison = "..matrice.Saison..
			", Code_entite = '"..matrice.comboEntite.."'";
	else
		cmd = "Update Evenement Set Code_saison = "..matrice.Saison..
			", Code_entite = '"..matrice.comboEntite.."'";
	end
	cmd = cmd.." Where Code = "..matrice.code_evenement;
	base:Query(cmd);
	if matrice.comboTypePoint == 'place' then
		cmd = "Update Evenement_Challenge Set Code_grille_point_place = '"..tGrille_Point_Place('Code', 0).."'";
	else
		cmd = "Update Evenement_Challenge SET Code_grille_point_place = NULL"
	end
	cmd = cmd.." Where Code_evenement = "..matrice.code_evenement;
	base:Query(cmd);
	LitMatriceCourses(false);
	SetDatadlgConfiguration();
	SetEnableControldlgConfiguration();
end

function ControleData()
	local ok = true;
	if not matrice.ErreurMessage then
		matrice.ErreurMessage = '';
	end
	if dlgConfig:GetWindowName('Saison'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nSaison manquante';
		ok = false;
	end
	if dlgConfig:GetWindowName('comboEntite'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nCode entité manquant';
		ok = false;
	end
	if dlgConfig:GetWindowName('comboActivite'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nCode activité manquant';
		ok = false;
	end
	if dlgConfig:GetWindowName('comboSexe'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nSexe des coureurs non renseigné !!';
		ok = false;
	end
	if dlgConfig:GetWindowName('comboPrendreBloc1'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nQuoi prendre en compte pour le bloc 1 ??';
		ok = false;
	end
	if not matrice.bloc2 then
		if dlgConfig:GetWindowName('comboTypePoint'):GetValue() == 'Points place' then
			if dlgConfig:GetWindowName('coefDefautCourseBloc1'):GetValue() == '' then
				matrice.ErreurMessage = matrice.ErreurMessage..'\nCoef par défaut des courses du bloc 1 ??';
				ok = false;
			end
		end
	elseif dlgConfig:GetWindowName('comboPrendreBloc2'):GetValue() == '' then 
		matrice.ErreurMessage = matrice.ErreurMessage..'\nQuoi prendre en compte pour le bloc 2 ??';
		ok = false;
		if dlgConfig:GetWindowName('comboTypePoint'):GetValue() == 'Points place' then
			if dlgConfig:GetWindowName('coefDefautCourseBloc2'):GetValue() == '' then
				matrice.ErreurMessage = matrice.ErreurMessage..'\nCoef par défaut des courses du bloc 2 ??';
				ok = false;
			end
		end
	end
	if dlgConfig:GetWindowName('comboTpsDuDernier'):GetValue() == 'Oui' and dlgConfig:GetWindowName('comboTypePoint'):GetValue() == 'Points place' then
		local malus_abd = tonumber(dlgConfig:GetWindowName('numMalusAbdDsq'):GetValue()) or -1;
		if malus_abd > 10 then
			matrice.ErreurMessage = matrice.ErreurMessage..'\nLe malus des ABD/DSQ ne peut pas être en points place !!';
			ok = false;
		end
		local malus_abs = tonumber(dlgConfig:GetWindowName('numMalusAbs'):GetValue()) or -1;
		if malus_abs > 10 then
			matrice.ErreurMessage = matrice.ErreurMessage..'\nLe malus des ABS ne peut pas être en points place !!';
			ok = false;
		end
	end
	return ok;
end

function SetEnableControldlgConfiguration();
	dlgConfig:GetWindowName('numMalusAbdDsq'):Enable(Eval(matrice.comboTpsDuDernier,'Oui'));
	dlgConfig:GetWindowName('numMalusAbs'):Enable(Eval(matrice.comboTpsDuDernier,'Oui'));
	dlgConfig:GetWindowName('comboGrille'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('numPtsPresence'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('numMinimumArrivee'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('coefReduction'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('numPtsMini'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('numPtsMaxi'):Enable(Eval(matrice.comboEntite,'FFS'));
	dlgConfig:GetWindowName('coefDefautCourseBloc1'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('coefDefautMancheBloc1'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	dlgConfig:GetWindowName('coefPourcentageMaxiBloc1'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	if matrice.bloc2 == true then
		dlgConfig:GetWindowName('coefDefautCourseBloc2'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
		dlgConfig:GetWindowName('coefDefautMancheBloc2'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
		dlgConfig:GetWindowName('comboPrendreBloc2'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):Enable(Eval(matrice.comboTypePoint, 'Points place'));
	else
		dlgConfig:GetWindowName('coefDefautCourseBloc2'):Enable(false);
		dlgConfig:GetWindowName('coefDefautMancheBloc2'):Enable(false);
		dlgConfig:GetWindowName('comboPrendreBloc2'):Enable(false);
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc2'):Enable(false);
		if Eval(matrice.comboTypePoint, 'Points place') then
			if string.find(matrice.comboPrendreBloc1, '1%.')then
				dlgConfig:GetWindowName('coefDefautMancheBloc1'):Enable(false);
			elseif string.find(matrice.comboPrendreBloc1, '2%.') then
				dlgConfig:GetWindowName('coefDefautCourseBloc1'):Enable(false);
				dlgConfig:GetWindowName('coefDefautMancheBloc1'):Enable(false);
			end
		end
	end
end

function SetDatadlgConfiguration()
	dlgConfig:GetWindowName('Titre'):SetValue(matrice.Titre);
	dlgConfig:GetWindowName('Saison'):SetValue(matrice.Saison);
	dlgConfig:GetWindowName('comboActivite'):SetValue(matrice.comboActivite);
	dlgConfig:GetWindowName('comboEntite'):SetValue(matrice.comboEntite);
	dlgConfig:GetWindowName('comboSexe'):SetValue(matrice.comboSexe);
	dlgConfig:GetWindowName('comboGarderInfQuota'):SetValue(matrice.comboGarderInfQuota);
	dlgConfig:GetWindowName('comboTypePoint'):SetValue(matrice.comboTypePoint);
	if matrice.numDepartMini > 0 then
		dlgConfig:GetWindowName('numDepartMini'):SetValue(matrice.numDepartMini);
	else
		dlgConfig:GetWindowName('numDepartMini'):SetValue('');
	end
	dlgConfig:GetWindowName('comboAbdDsq'):SetValue(matrice.comboAbdDsq);
	dlgConfig:GetWindowName('comboTpsDuDernier'):SetValue(matrice.comboTpsDuDernier);
	if matrice.comboTpsDuDernier == 'Oui' and matrice.numMalusAbdDsq > 0 then
		dlgConfig:GetWindowName('numMalusAbdDsq'):SetValue(matrice.numMalusAbdDsq);
	else
		dlgConfig:GetWindowName('numMalusAbdDsq'):SetValue('');
	end
	if matrice.comboTpsDuDernier == 'Oui' and matrice.numMalusAbs > 0 then
		dlgConfig:GetWindowName('numMalusAbs'):SetValue(matrice.numMalusAbs);
	else
		dlgConfig:GetWindowName('numMalusAbs'):SetValue('');
	end
	dlgConfig:GetWindowName('comboResultatPar'):SetValue(matrice.comboResultatPar);
	dlgConfig:GetWindowName('comboTriSortie'):SetValue(matrice.comboTriSortie);
	dlgConfig:GetWindowName('comboPresentationCourses'):SetValue(matrice.comboPresentationCourses);
	dlgConfig:GetWindowName('comboOrientation'):SetValue(matrice.comboOrientation);
	matrice.numArretCalculApres = matrice.numArretCalculApres or 0;
	if matrice.numArretCalculApres > 0 then
		dlgConfig:GetWindowName('numArretCalculApres'):SetSelection(matrice.numArretCalculApres);
	end

	
	dlgConfig:GetWindowName('numPtsPresence'):SetValue(matrice.numPtsPresence);
	dlgConfig:GetWindowName('numEtapeMini'):SetValue(matrice.numEtapeMini);
	for i = 1, 2 do
		dlgConfig:GetWindowName('comboPrendreBloc'..i):SetValue(matrice['comboPrendreBloc'..i]);
		dlgConfig:GetWindowName('coefPourcentageMaxiBloc'..i):SetValue(matrice['coefPourcentageMaxiBloc'..i]);
		dlgConfig:GetWindowName('coefDefautCourseBloc'..i):SetValue(matrice['coefDefautCourseBloc'..i]);
		dlgConfig:GetWindowName('coefDefautMancheBloc'..i):SetValue(matrice['coefDefautMancheBloc'..i]);
	end

	if string.find(matrice.comboTypePoint, 'place') then
		if matrice.numMinimumArrivee > 0 then
			dlgConfig:GetWindowName('numMinimumArrivee'):SetValue(matrice.numMinimumArrivee);
		end
		if matrice.coefReduction > 0 then
			dlgConfig:GetWindowName('coefReduction'):SetValue(matrice.coefReduction);
		end
		dlgConfig:GetWindowName('numPtsPresence'):SetValue(matrice.numPtsPresence);
		if matrice.numPtsMini > 0 then
			dlgConfig:GetWindowName('numPtsMini'):SetValue(matrice.numPtsMini);
		end
		if matrice.comboGrille:len() > 0 then
			dlgConfig:GetWindowName('comboGrille'):SetValue(matrice.comboGrille);
		else
			app.GetAuiFrame():MessageBox(
				"N'oubliez pas de renseigner la grille de points à prendre en compte !!", 
				"Grille de points",
				msgBoxStyle.OK + msgBoxStyle.ICON_WARNING);
		end
	end
	if matrice.numPtsMaxi < 9999 then
		dlgConfig:GetWindowName('numPtsMaxi'):SetValue(matrice.numPtsMaxi);
	end
	SetEnableControldlgConfiguration();
end

-- point d'entrée du script par le C++
function OnConfiguration(cparams)
	matrice = {};
	matrice.lire_courses = true;
	if cparams then
		matrice.code_evenement = cparams.code_evenement;
	else
		return false;
	end
	script_version = '2026.22';
	-- vérification de l'existence d'une version plus récente du script.
	-- Ex de retour : LiveDraw=5.94,Matrices=5.92,TimingReport=4.2
	if app.GetVersion() >= '4.4c' then 		-- début d'implementation de la fonction UpdateRessource
		indice_return = 2;
		local url = 'https://agilsport.fr/bta_alpin/versionsPG.txt'
		version = curl.AsyncGET(wnd.GetParentFrame(), url);
	end
	local updatefile = './tmp/updatesPG.txt';
	if app.FileExists(updatefile) then
		local f = io.open(updatefile, 'r')
		for lines in f:lines() do
			alire = lines;
		end
		io.close(f);
		app.RemoveFile(updatefile);
		app.LaunchDefaultEditor('./'..alire);
	end


	matrice.dlgPosit = {};
	-- matrice.dlgPosit.width = display:GetSize().width;
	-- matrice.dlgPosit.height = display:GetSize().height -30;
	-- matrice.dlgPosit.x = 1;
	-- matrice.dlgPosit.y = 1;
	matrice.dlgPosit.width = display:GetSize().width;
	matrice.dlgPosit.height = 1080;
	matrice.dlgPosit.x = 1;
	matrice.dlgPosit.y = 1;
	base = base or sqlBase.Clone();
	code_coureur_pour_debug = "FFS2847857";		-- provoque tous les affichages pour débug propres à ce Code_coureur
	code_debug = "";
	matrice.debug = false;
	if matrice.debug == false then
		code_coureur_pour_debug = '';
	end
	tEvenement = base:GetTable('Evenement');
	base:TableLoad(tEvenement, 'Select * From Evenement Where Code = '..matrice.code_evenement);
	if tEvenement:GetCell('Code_activite', 0) ~= 'CHA-CMB' then
		app.GetAuiFrame():MessageBox(
			"Une Erreur est intervenue dansla sélection du Challenge.\nVeuillez sélectionner à nouveau le Challenge dans la grille des courses ! ", 
			"Erreur de sélection",
			msgBoxStyle.OK + msgBoxStyle.ICON_WARNING
			);
		return false;
	end
	tEpreuve_Alpine = base:GetTable('Epreuve_Alpine');
	tEvenement_Challenge = base:GetTable('Evenement_Challenge');
	tEvenement_Matrice = base:GetTable('Evenement_Matrice');
	tEpreuveEvenement_Challenge = base:GetTable('EpreuveEvenement_Challenge');
	tSaison = base:GetTable('Saison');
	tEntite = base:GetTable('Entite');
	tCorrespondance = base:GetTable('Correspondance');
	tDiscipline = base:GetTable('Discipline');
	tComite = base:GetTable('Comite');
	tClub = base:GetTable('Club');
	tType_Classement = base:GetTable('Type_Classement');
	tGrille_Point_Place = base:GetTable('Grille_Point_Place');
	tPlace_Valeur = base:GetTable('Place_Valeur');
	tRegroupement = base:GetTable('Regroupement');
	tResultat = base:GetTable('Resultat');
	tResultat_Manche = base:GetTable('Resultat_Manche');
	tListe = base:GetTable('Liste');
	tActivite = base:GetTable('Activite');
	tClassement_Coureur = base:GetTable('Classement_Coureur');

	local cmd = 'Select * from EpreuveEvenement_Challenge Where Code_evenement = '..matrice.code_evenement;
	tEpreuveEvenement_Challenge	= base:TableLoad(cmd);
	if tEpreuveEvenement_Challenge:GetNbRows() > 0 then
		local chaine = '';
		local separateur = '';
		for i = 0, tEpreuveEvenement_Challenge:GetNbRows() - 1 do
			chaine = chaine ..separateur..tEpreuveEvenement_Challenge:GetCellInt('Ev_Code', i);
			separateur = ',';
		end
		-- on fait un replace de Evenement_selection dans la table Evenement_Matrice
		AddRowEvenement_Matrice('Evenement_selection', chaine);
	else
		local cmd = 'DELETE from Evenement_Matrice where Code_evenement = '..matrice.code_evenement..' And Cle = "Evenement_selection"';
		base:Query(cmd);
		matrice.Evenement_selection = '-1';
		if tMatrice_Courses then
			tMatrice_Courses:RemoveAllRows();
		end
	end

	
	local xml_config = app.GetPath()..'/challenge/matrice_config.xml';
	if not app.FileExists(xml_config) then
		CreateXMLConfig();
	end
	local xml_layers = app.GetPath()..'/edition/layer.perso.xml';
	if not app.FileExists(xml_layers) then
		CreateXMLLayerPerso(xml_layers);
	end
	VerifNodePodium();
	XML = app.GetPath().."/challenge/matrice.xml";
	doc = xmlDocument.Create(XML);
	
	local cmd = 'Select * From Evenement_Matrice Where Code_evenement = '..matrice.code_evenement..' Order By Cle';
	base:TableLoad(tEvenement_Matrice, cmd);
	matrice.Evenement_selection = GetValue('Evenement_selection', '');
	activite = {'ALP', 'BIATH', 'FOND'};
	sexe = {'F', 'M'};
	matrice.label_matrice = ' du Challenge / Combiné n° '..matrice.code_evenement..'   (version '..script_version..')';
	base:TableLoad(tEvenement_Challenge, 'Select * From Evenement_Challenge Where Code_evenement = '..matrice.code_evenement);
	matrice.code_grille = tEvenement_Challenge:GetCell('Code_grille_point_place', 0);
		
	Interrogation();
	matrice.code_activite = tEvenement:GetCell('Code_activite', 0);
	matrice.Titre = tEvenement:GetCell('Nom', 0);
	matrice.Saison = tEvenement:GetCell('Code_saison', 0);
	base:TableLoad(tSaison, 'Select * From Saison Where Code > 0 Order By Code DESC');
	base:TableLoad(tEntite, "Select * From Entite Where Code In('FFS', 'FIS') Order By Code DESC");
	base:TableLoad(tActivite, "Select * From Activite Where Code In('ALP')");
	CreateTablesCombo();
	AffichedlgConfiguration();
end
