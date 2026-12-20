// Domovoi: brew what Geralt knows, the way the alchemy menu does it.
// Potions, oils and bombs are single items that meditation refills with alcohol, so every
// recipe only needs brewing once, at the best level Geralt knows. Order: healing potions,
// oils, other potions, bombs. Decoctions, dyes, substances, alcohol and quest items are never
// brewed (they use up rare ingredients or are not refilled).

function Domovoi_IsHealingPotion( itemName : name ) : bool
{
	var text : string;

	text = NameToString( itemName );
	return StrStartsWith( text, "Swallow" ) || StrStartsWith( text, "Full Moon" ) || StrStartsWith( text, "White Raffards Decoction" );
}

// Lower number = brewed earlier; -1 = never.
function Domovoi_BrewGroup( recipe : SAlchemyRecipe ) : int
{
	if ( !theGame.GetDefinitionsManager().IsItemSingletonItem( recipe.cookedItemName ) )
	{
		return -1;
	}
	switch ( recipe.cookedItemType )
	{
		case EACIT_Potion:
			if ( Domovoi_IsHealingPotion( recipe.cookedItemName ) )
			{
				return 0;
			}
			return 2;
		case EACIT_Oil:
			return 1;
		case EACIT_Bomb:
			return 3;
	}
	return -1;
}

function Domovoi_Brew( report : CDomovoiReport )
{
	var alchemy : W3AlchemyManager;
	var recipes : array< SAlchemyRecipe >;
	var brewed : array< string >;
	var group, pass, level, i, cooked : int;
	var text : string;

	if ( thePlayer.IsUsingVehicle() )
	{
		return;
	}

	for ( pass = 0; pass < 4; pass += 1 )
	{
		alchemy = new W3AlchemyManager in thePlayer;
		alchemy.Init();
		recipes = alchemy.GetRecipes( false );
		cooked = 0;

		for ( group = 0; group <= 3; group += 1 )
		{
			// Best level first, so a known enhanced recipe wins over the basic one.
			for ( level = 5; level >= 0; level -= 1 )
			{
				for ( i = 0; i < recipes.Size(); i += 1 )
				{
					if ( recipes[i].level != level || Domovoi_BrewGroup( recipes[i] ) != group )
					{
						continue;
					}
					if ( alchemy.CanCookRecipe( recipes[i].recipeName ) != EAE_NoException )
					{
						continue;
					}
					alchemy.CookItem( recipes[i].recipeName );
					brewed.PushBack( GetLocStringByKeyExt( thePlayer.inv.GetItemLocalizedNameByName( recipes[i].cookedItemName ) ) );
					cooked += 1;
				}
			}
		}
		if ( cooked == 0 )
		{
			break;
		}
	}

	if ( brewed.Size() == 0 )
	{
		return;
	}
	text = "Brewed ";
	for ( i = 0; i < brewed.Size(); i += 1 )
	{
		if ( i > 0 )
		{
			text += ", ";
		}
		text += brewed[i];
	}
	report.Add( text + "." );
}
