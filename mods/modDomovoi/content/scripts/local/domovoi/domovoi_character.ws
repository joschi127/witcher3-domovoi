// Domovoi: develop the character along one of four builds, as the player would in the character
// menu: spend free skill points (CanLearnSkill / AddSkill), put the build's skills into the
// unlocked skill slots, and, once Blood and Wine has enabled mutations, research and equip a
// mutation of the build's colour. The 5.x skill tree is a grid: a skill is learnable once a
// neighbour is learned, so a wanted skill that is not learnable yet is reached through its
// required neighbours.
//
// Builds (DomovoiBuild option index):
//   0 Sword and signs, Griffin school (default)   1 Sword, Wolf school
//   2 Signs, Griffin school                        3 Alchemy, Manticore school
// All four schools reward medium armour.

function Domovoi_BuildIndex() : int
{
	var value : string;

	value = theGame.GetInGameConfigWrapper().GetVarValue( 'Domovoi', 'DomovoiBuild' );
	if ( value == "1" || value == "2" || value == "3" )
	{
		return StringToInt( value, 0 );
	}
	return 0;
}

// The skills of a build in the order they are learned and slotted; each up to its last level.
function Domovoi_BuildSkills( build : int ) : array< name >
{
	var list : array< name >;

	if ( build == 1 )
	{
		list.PushBack( 'perk_26' );     // Wolf School Techniques
		list.PushBack( 'sword_s22' );   // Muscle Memory
		list.PushBack( 'sword_s23' );   // Strength Training
		list.PushBack( 'sword_s25' );   // Crushing Blow
		list.PushBack( 'sword_s24' );   // Three Strikes
		list.PushBack( 'sword_s20' );   // Razor Focus
		list.PushBack( 'sword_s18' );   // Undying
		list.PushBack( 'sword_s16' );   // Resolve
		list.PushBack( 'sword_s36' );   // Fleet-Footed
		list.PushBack( 'sword_s35' );   // Whirl
		list.PushBack( 'sword_s32' );   // Lightning Reflexes
		list.PushBack( 'sword_s31' );   // Counterattack
		list.PushBack( 'sword_s28' );   // Sunder Armor
		list.PushBack( 'sword_s2' );    // Rend
		list.PushBack( 'sword_s33' );   // Arrow Deflection
		list.PushBack( 'perk_40' );     // Battle Frenzy
		list.PushBack( 'perk_31' );     // Attack is the Best Defense
	}
	else if ( build == 2 )
	{
		list.PushBack( 'perk_24' );     // Griffin School Techniques
		list.PushBack( 'magic_s8' );    // Melt Armor
		list.PushBack( 'magic_s28' );   // Firestream
		list.PushBack( 'magic_s4' );    // Active Shield
		list.PushBack( 'magic_s20' );   // Far-Reaching Aard
		list.PushBack( 'magic_s42' );   // Sustained Glyphs
		list.PushBack( 'magic_s3' );    // Magic Trap
		list.PushBack( 'magic_s11' );   // Supercharged Glyphs
		list.PushBack( 'magic_s17' );   // Delusion
		list.PushBack( 'magic_s31' );   // Puppetmaster
		list.PushBack( 'magic_s36' );   // Fortify Signs
		list.PushBack( 'magic_s19' );   // Domination
		list.PushBack( 'magic_s1' );    // Aard Sweep
		list.PushBack( 'magic_s33' );   // Shockwave
		list.PushBack( 'magic_s35' );   // Catalyst
		list.PushBack( 'perk_34' );     // Anger Management
		list.PushBack( 'perk_41' );     // Gourmand
	}
	else if ( build == 3 )
	{
		list.PushBack( 'perk_27' );     // Manticore School Techniques
		list.PushBack( 'alchemy_s2' );  // Refreshment
		list.PushBack( 'alchemy_s8' );  // Efficiency
		list.PushBack( 'alchemy_s27' ); // Hunter Instinct
		list.PushBack( 'alchemy_s18' ); // Acquired Tolerance
		list.PushBack( 'alchemy_s16' ); // Frenzy
		list.PushBack( 'alchemy_s20' ); // Endure Pain
		list.PushBack( 'alchemy_s12' ); // Poisoned Blades
		list.PushBack( 'alchemy_s5' );  // Protective Coating
		list.PushBack( 'alchemy_s13' ); // Tissue Transmutation
		list.PushBack( 'alchemy_s3' );  // Delayed Recovery
		list.PushBack( 'alchemy_s24' ); // High Tolerance
		list.PushBack( 'alchemy_s15' ); // Fast Metabolism
		list.PushBack( 'perk_33' );     // Metabolic Control
		list.PushBack( 'perk_30' );     // Survival Instinct
	}
	else
	{
		list.PushBack( 'perk_24' );     // Griffin School Techniques
		list.PushBack( 'sword_s22' );   // Muscle Memory
		list.PushBack( 'sword_s23' );   // Strength Training
		list.PushBack( 'magic_s4' );    // Active Shield
		list.PushBack( 'sword_s25' );   // Crushing Blow
		list.PushBack( 'sword_s24' );   // Three Strikes
		list.PushBack( 'magic_s8' );    // Melt Armor
		list.PushBack( 'magic_s28' );   // Firestream
		list.PushBack( 'sword_s20' );   // Razor Focus
		list.PushBack( 'sword_s18' );   // Undying
		list.PushBack( 'sword_s33' );   // Arrow Deflection
		list.PushBack( 'sword_s36' );   // Fleet-Footed
		list.PushBack( 'sword_s35' );   // Whirl
		list.PushBack( 'magic_s20' );   // Far-Reaching Aard
		list.PushBack( 'sword_s16' );   // Resolve
		list.PushBack( 'perk_34' );     // Anger Management
		list.PushBack( 'perk_41' );     // Gourmand
	}
	return list;
}

// The mutation colour that fits the build: red for sword builds, blue for signs, green for alchemy.
function Domovoi_BuildColor( build : int ) : ESkillColor
{
	if ( build == 2 )
	{
		return SC_Blue;
	}
	if ( build == 3 )
	{
		return SC_Green;
	}
	return SC_Red;
}

// The armour weight the build's school rewards (Cat light, Bear heavy, the others medium).
function Domovoi_BuildArmorType() : EArmorType
{
	return EAT_Medium;
}

// ---------------------------------------------------------------------------------------------
// Access to the skill data the ability manager keeps
// ---------------------------------------------------------------------------------------------

// Skills of the 5.x tree; older skills without these flags are not shown in the character menu.
@addMethod( W3PlayerAbilityManager )
function Domovoi_IsInTree( skill : ESkill ) : bool
{
	if ( skill == S_SUndefined || (int)skill >= skills.Size() )
	{
		return false;
	}
	return ( skills[skill].isReworked || skills[skill].isUnchangedLegacy ) && !skills[skill].isCoreSkill;
}

@addMethod( W3PlayerAbilityManager )
function Domovoi_RequiredSkills( skill : ESkill ) : array< ESkill >
{
	return skills[skill].requiredSkills;
}

@addMethod( W3PlayerAbilityManager )
function Domovoi_SkillLevel( skill : ESkill ) : int
{
	return skills[skill].level;
}

@addMethod( W3PlayerAbilityManager )
function Domovoi_SkillMaxLevel( skill : ESkill ) : int
{
	return skills[skill].maxLevel;
}

@addMethod( W3PlayerAbilityManager )
function Domovoi_SkillTitle( skill : ESkill ) : string
{
	return GetLocStringByKeyExt( skills[skill].localisationNameKey );
}

// ---------------------------------------------------------------------------------------------
// Skill points
// ---------------------------------------------------------------------------------------------

// Learn one level of the skill, or of a required neighbour on the way to it.
function Domovoi_LearnToward( manager : W3PlayerAbilityManager, skill : ESkill, depth : int, report : CDomovoiReport ) : bool
{
	var witcher : W3PlayerWitcher;
	var required : array< ESkill >;
	var i : int;

	witcher = GetWitcherPlayer();
	if ( !manager.Domovoi_IsInTree( skill ) )
	{
		return false;
	}
	if ( manager.CanLearnSkill( skill ) )
	{
		witcher.AddSkill( skill );
		report.Add( "Learned " + manager.Domovoi_SkillTitle( skill ) + " (level " + manager.Domovoi_SkillLevel( skill ) + ")." );
		return true;
	}
	if ( depth <= 0 || manager.HasLearnedSkill( skill ) )
	{
		return false;
	}
	required = manager.Domovoi_RequiredSkills( skill );
	for ( i = 0; i < required.Size(); i += 1 )
	{
		if ( !manager.HasLearnedSkill( required[i] ) && Domovoi_LearnToward( manager, required[i], depth - 1, report ) )
		{
			return true;
		}
	}
	return false;
}

// Spend free points on the build's skills, in order, each up to its last level.
// Returns true when every skill of the build is complete.
function Domovoi_SpendSkillPoints( manager : W3PlayerAbilityManager, wanted : array< ESkill >, report : CDomovoiReport ) : bool
{
	var witcher : W3PlayerWitcher;
	var i, guard : int;
	var progressed, complete : bool;

	witcher = GetWitcherPlayer();
	for ( guard = 0; guard < 60; guard += 1 )
	{
		progressed = false;
		complete = true;
		for ( i = 0; i < wanted.Size(); i += 1 )
		{
			if ( !manager.Domovoi_IsInTree( wanted[i] ) )
			{
				continue;
			}
			if ( manager.Domovoi_SkillLevel( wanted[i] ) >= manager.Domovoi_SkillMaxLevel( wanted[i] ) )
			{
				continue;
			}
			complete = false;
			if ( witcher.levelManager.GetPointsFree( ESkillPoint ) <= 0 )
			{
				return false;
			}
			if ( Domovoi_LearnToward( manager, wanted[i], 4, report ) )
			{
				progressed = true;
				break;
			}
		}
		if ( complete )
		{
			return true;
		}
		if ( !progressed )
		{
			return false;
		}
	}
	return false;
}

// ---------------------------------------------------------------------------------------------
// Skill slots
// ---------------------------------------------------------------------------------------------

function Domovoi_SkillRank( wanted : array< ESkill >, skill : ESkill ) : int
{
	var i : int;

	for ( i = 0; i < wanted.Size(); i += 1 )
	{
		if ( wanted[i] == skill )
		{
			return i;
		}
	}
	return 1000;
}

// Put the learned skills of the build into the unlocked slots, best first. A slot holding a
// skill outside the build, or one further down the build, is taken over by a better one.
// Learned skills outside the build only fill slots that would stay empty.
function Domovoi_SlotSkills( manager : W3PlayerAbilityManager, wanted : array< ESkill >, report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var slots : array< SSkillSlot >;
	var i, s, worstSlot, worstRank, rank : int;
	var skill : ESkill;
	var learned : array< ESkill >;

	witcher = GetWitcherPlayer();
	for ( i = 0; i < wanted.Size(); i += 1 )
	{
		skill = wanted[i];
		if ( !manager.HasLearnedSkill( skill ) || manager.IsSkillEquipped( skill ) )
		{
			continue;
		}
		slots = witcher.GetSkillSlots();
		worstSlot = -1;
		worstRank = i;
		for ( s = 0; s < slots.Size(); s += 1 )
		{
			if ( !slots[s].unlocked )
			{
				continue;
			}
			if ( slots[s].socketedSkill == S_SUndefined )
			{
				worstSlot = slots[s].id;
				worstRank = 10000;
				break;
			}
			rank = Domovoi_SkillRank( wanted, slots[s].socketedSkill );
			if ( rank > worstRank )
			{
				worstRank = rank;
				worstSlot = slots[s].id;
			}
		}
		if ( worstSlot >= 0 && witcher.EquipSkill( skill, worstSlot ) )
		{
			report.Add( "Slotted " + manager.Domovoi_SkillTitle( skill ) + "." );
		}
	}

	// Leftover empty slots: any other learned skill of the tree.
	for ( i = 0; i < (int)S_Perk_MAX; i += 1 )
	{
		skill = (ESkill)i;
		if ( manager.Domovoi_IsInTree( skill ) && manager.HasLearnedSkill( skill ) && !manager.IsSkillEquipped( skill ) )
		{
			learned.PushBack( skill );
		}
	}
	for ( i = 0; i < learned.Size(); i += 1 )
	{
		slots = witcher.GetSkillSlots();
		for ( s = 0; s < slots.Size(); s += 1 )
		{
			if ( slots[s].unlocked && slots[s].socketedSkill == S_SUndefined )
			{
				if ( witcher.EquipSkill( learned[i], slots[s].id ) )
				{
					report.Add( "Slotted " + manager.Domovoi_SkillTitle( learned[i] ) + "." );
				}
				break;
			}
		}
	}
}

// ---------------------------------------------------------------------------------------------
// Mutations (Blood and Wine; the game enables the system during that story)
// ---------------------------------------------------------------------------------------------

function Domovoi_MutationHasColor( witcher : W3PlayerWitcher, mutationType : EPlayerMutationType, color : ESkillColor ) : bool
{
	var mutationData : SMutation;

	mutationData = witcher.GetMutation( mutationType );
	return mutationData.colors.Contains( color );
}

function Domovoi_MutationTitle( witcher : W3PlayerWitcher, mutationType : EPlayerMutationType ) : string
{
	var mutationData : SMutation;

	mutationData = witcher.GetMutation( mutationType );
	return GetLocStringByKeyExt( NameToString( mutationData.localizationNameKey ) );
}

// Hand greater mutagens of one colour to a mutation's research, as many as it still needs.
function Domovoi_ResearchWithMutagens( witcher : W3PlayerWitcher, mutationType : EPlayerMutationType, missing : int, itemName : name ) : bool
{
	var inv : CInventoryComponent;
	var item : SItemUniqueId;
	var available : int;

	if ( missing <= 0 )
	{
		return false;
	}
	inv = witcher.GetInventory();
	available = inv.GetItemQuantityByName( itemName );
	if ( available <= 0 )
	{
		return false;
	}
	item = inv.GetFirstUnusedMutagenByName( itemName );
	if ( !inv.IsIdValid( item ) )
	{
		return false;
	}
	return witcher.MutationResearchWithItem( mutationType, item, Min( missing, available ) );
}

// Research the next mutation of the build's colour with what is at hand; skill points go there
// only after the build's skills are complete. Then equip the best researched mutation of that
// colour if none of that colour is equipped.
function Domovoi_DevelopMutations( build : int, skillsComplete : bool, report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var color : ESkillColor;
	var mutationType, chosen : EPlayerMutationType;
	var mutationData : SMutation;
	var i, points, need : int;
	var changed : bool;

	witcher = GetWitcherPlayer();
	if ( !witcher.IsMutationSystemEnabled() )
	{
		return;
	}
	color = Domovoi_BuildColor( build );

	for ( i = (int)EPMT_Mutation1; i <= (int)EPMT_Mutation12; i += 1 )
	{
		mutationType = (EPlayerMutationType)i;
		if ( witcher.IsMutationResearched( mutationType ) || !Domovoi_MutationHasColor( witcher, mutationType, color ) )
		{
			continue;
		}
		if ( !witcher.CanResearchMutation( mutationType ) )
		{
			continue;
		}
		mutationData = witcher.GetMutation( mutationType );
		changed = false;
		changed = Domovoi_ResearchWithMutagens( witcher, mutationType,
			mutationData.progress.redRequired - mutationData.progress.redUsed, 'Greater mutagen red' ) || changed;
		changed = Domovoi_ResearchWithMutagens( witcher, mutationType,
			mutationData.progress.greenRequired - mutationData.progress.greenUsed, 'Greater mutagen green' ) || changed;
		changed = Domovoi_ResearchWithMutagens( witcher, mutationType,
			mutationData.progress.blueRequired - mutationData.progress.blueUsed, 'Greater mutagen blue' ) || changed;
		if ( skillsComplete )
		{
			need = mutationData.progress.skillpointsRequired - mutationData.progress.skillpointsUsed;
			points = Min( need, witcher.levelManager.GetPointsFree( ESkillPoint ) );
			if ( points > 0 && witcher.MutationResearchWithSkillPoints( mutationType, points ) )
			{
				changed = true;
			}
		}
		if ( changed )
		{
			if ( witcher.IsMutationResearched( mutationType ) )
			{
				report.Add( "Researched the mutation " + Domovoi_MutationTitle( witcher, mutationType ) + "." );
			}
			else
			{
				report.Add( "Advanced the research of " + Domovoi_MutationTitle( witcher, mutationType ) + "." );
			}
		}
		// One mutation at a time, so materials are not spread thin.
		break;
	}

	if ( witcher.GetEquippedMutationType() != EPMT_None
		&& Domovoi_MutationHasColor( witcher, witcher.GetEquippedMutationType(), color ) )
	{
		return;
	}
	chosen = EPMT_None;
	for ( i = (int)EPMT_Mutation12; i >= (int)EPMT_Mutation1; i -= 1 )
	{
		mutationType = (EPlayerMutationType)i;
		if ( witcher.IsMutationResearched( mutationType ) && Domovoi_MutationHasColor( witcher, mutationType, color ) )
		{
			chosen = mutationType;
			break;
		}
	}
	if ( chosen != EPMT_None && witcher.SetEquippedMutation( chosen ) )
	{
		report.Add( "Equipped the mutation " + Domovoi_MutationTitle( witcher, chosen ) + "." );
	}
}

// ---------------------------------------------------------------------------------------------
// Entry point from Domovoi_Tidy
// ---------------------------------------------------------------------------------------------

function Domovoi_DevelopCharacter( report : CDomovoiReport )
{
	var witcher : W3PlayerWitcher;
	var manager : W3PlayerAbilityManager;
	var names : array< name >;
	var wanted : array< ESkill >;
	var i, build : int;
	var complete : bool;

	witcher = GetWitcherPlayer();
	manager = (W3PlayerAbilityManager)witcher.abilityManager;
	if ( !manager || !manager.IsInitialized() )
	{
		return;
	}
	build = Domovoi_BuildIndex();
	names = Domovoi_BuildSkills( build );
	for ( i = 0; i < names.Size(); i += 1 )
	{
		wanted.PushBack( SkillNameToEnum( names[i] ) );
	}
	complete = Domovoi_SpendSkillPoints( manager, wanted, report );
	Domovoi_SlotSkills( manager, wanted, report );
	if ( Domovoi_IsOn( 'DomovoiMutations' ) )
	{
		Domovoi_DevelopMutations( build, complete, report );
	}
}
