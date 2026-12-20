// Domovoi: diagnostic dump of the 5.x skill tree, to design the character builds.
// Runs only in the automated test (hidden switch DomovoiTestTidy). The dump goes into the hidden
// options DomovoiDump0..DomovoiDump15, so it can be read from dx12user.settings after the run.
// One entry per skill: index|name|path|subpath|level/max|cost|flags|row,col|required|title

@addMethod( W3PlayerAbilityManager )
function Domovoi_SkillCount() : int
{
	return skills.Size();
}

@addMethod( W3PlayerAbilityManager )
function Domovoi_SkillDumpEntry( index : int ) : string
{
	var skill : SSkill;
	var flags, required : string;
	var j : int;

	skill = skills[index];
	if ( skill.isReworked )
	{
		flags += "R";
	}
	if ( skill.isUnchangedLegacy )
	{
		flags += "L";
	}
	if ( skill.isCoreSkill )
	{
		flags += "C";
	}
	if ( skill.requiredSkillsIsAlternative )
	{
		flags += "A";
	}
	for ( j = 0; j < skill.requiredSkills.Size(); j += 1 )
	{
		required += (int)skill.requiredSkills[j] + " ";
	}
	return index + "|" + NameToString( SkillEnumToName( skill.skillType ) ) + "|" + (int)skill.skillPath
		+ "|" + (int)skill.skillSubPath + "|" + skill.level + "/" + skill.maxLevel + "|" + skill.cost
		+ "|" + flags + "|" + skill.gridRow + "," + skill.gridColumn + "|" + required
		+ "|" + GetLocStringByKeyExt( skill.localisationNameKey );
}

function Domovoi_DumpVar( part : int ) : name
{
	switch ( part )
	{
		case 0: return 'DomovoiDump0';
		case 1: return 'DomovoiDump1';
		case 2: return 'DomovoiDump2';
		case 3: return 'DomovoiDump3';
		case 4: return 'DomovoiDump4';
		case 5: return 'DomovoiDump5';
		case 6: return 'DomovoiDump6';
		case 7: return 'DomovoiDump7';
		case 8: return 'DomovoiDump8';
		case 9: return 'DomovoiDump9';
		case 10: return 'DomovoiDump10';
		case 11: return 'DomovoiDump11';
		case 12: return 'DomovoiDump12';
		case 13: return 'DomovoiDump13';
		case 14: return 'DomovoiDump14';
		case 15: return 'DomovoiDump15';
	}
	return 'DomovoiDump15';
}

function Domovoi_DumpSkills()
{
	var manager : W3PlayerAbilityManager;
	var config : CInGameConfigWrapper;
	var chunk, skillLine : string;
	var i, part, slots, unlocked : int;
	var slotList : array< SSkillSlot >;
	var witcher : W3PlayerWitcher;

	witcher = GetWitcherPlayer();
	manager = (W3PlayerAbilityManager)witcher.abilityManager;
	if ( !manager )
	{
		return;
	}
	config = theGame.GetInGameConfigWrapper();
	slotList = witcher.GetSkillSlots();
	for ( i = 0; i < slotList.Size(); i += 1 )
	{
		if ( slotList[i].unlocked )
		{
			unlocked += 1;
		}
	}
	chunk = "level=" + witcher.GetLevel() + " freePoints=" + witcher.levelManager.GetPointsFree( ESkillPoint )
		+ " slots=" + slotList.Size() + " unlocked=" + unlocked + " skills=" + manager.Domovoi_SkillCount() + " ;";
	part = 0;
	for ( i = 0; i < manager.Domovoi_SkillCount(); i += 1 )
	{
		skillLine = manager.Domovoi_SkillDumpEntry( i );
		if ( StrLen( chunk ) + StrLen( skillLine ) > 1800 && part < 15 )
		{
			config.SetVarValue( 'Domovoi', Domovoi_DumpVar( part ), chunk );
			part += 1;
			chunk = "";
		}
		chunk += skillLine + " ;";
	}
	config.SetVarValue( 'Domovoi', Domovoi_DumpVar( part ), chunk );
}
