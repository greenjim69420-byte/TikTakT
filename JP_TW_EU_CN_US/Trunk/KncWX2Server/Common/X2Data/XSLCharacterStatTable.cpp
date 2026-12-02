#include ".\XSLCharacterStatTable.h"
#include "neterror.h"
#include "XSLItemManager.h"
#include <math.h>
#include <algorithm>	// STARTSCALE
// TRANSWEAPON 2026-11-22: transcended characters (2nd/3rd job, Lv70+) get the weapon part modifier of the newer
// TRANSCENDENTAL_EQIP_POSITION_RELATIVE_STAT_TABLE (weapon defence 0.08) on Lv70+ weapons. Use level >= 70 stands in
// for the character level (a weapon cannot be worn above the character level).
static std::map< int, CXSLCharacterStatTable::KCharStatData > s_mapTransEqipStat;


//{{ 2013. 05. 20	최육사	아이템 개편
#ifdef SERV_NEW_ITEM_SYSTEM_2013_05


ImplementRefreshSingleton( CXSLCharacterStatTable );

CXSLCharacterStatTable::CXSLCharacterStatTable(void)
{
}

CXSLCharacterStatTable::~CXSLCharacterStatTable(void)
{	
}

ImplToStringW( CXSLCharacterStatTable )
{
	stm_	<< L"----------[ Character Stat Table ]----------" << std::endl
			<< TOSTRINGW( m_mapCharStatDataTable.size() )
			<< TOSTRINGW( m_mapClassStatDataTable.size() )
			<< TOSTRINGW( m_mapEqipStatDataTable.size() )
		;

	return stm_;
}

ImplementLuaScriptParser( CXSLCharacterStatTable )
{
	lua_tinker::class_add<CXSLCharacterStatTable>( GetLuaState(), "CXSLCharacterStatTable" );
	//lua_tinker::class_def<CXSLCharacterStatTable>( GetLuaState(), "AddSocketData_LUA",		 &CXSLCharacterStatTable::AddSocketData_LUA );
	lua_tinker::class_def<CXSLCharacterStatTable>( GetLuaState(), "dump",					 &CXSLCharacterStatTable::Dump );

	lua_tinker::decl( GetLuaState(), "g_pCX2SocketItem", this );
}

bool CXSLCharacterStatTable::OpenScriptFile_CharacterStatTable()
{
	KLuaManager luaManager;

	KAutoPath kautoPaht;
	std::string strFile;

	strFile = "Enum.lua";
	kautoPaht.GetPullPath( strFile );
	if( luaManager.DoFile( strFile.c_str() ) == E_FAIL )
	{
		START_LOG( cerr, strFile )
			<< END_LOG;
		return false;
	}

	strFile = "DungeonEnum.lua";
	kautoPaht.GetPullPath( strFile );
	if( luaManager.DoFile( strFile.c_str() ) == E_FAIL )
	{
		START_LOG( cerr, strFile )
			<< END_LOG;
		return false;
	}

	strFile = "DLG_Map_Enum.lua";
	kautoPaht.GetPullPath( strFile );

	if( luaManager.DoFile( strFile.c_str() ) == E_FAIL )
	{
		START_LOG( cerr, strFile )
			<< END_LOG;
		return false;
	}

	strFile = "CharacterStatTable.lua";
	kautoPaht.GetPullPath( strFile );

	if( luaManager.DoFile( strFile.c_str() ) == E_FAIL )
	{
		START_LOG( cerr, strFile )
			<< END_LOG;

		return false;
	}

	// 장비 장착 부위 별 능력치
	if( luaManager.BeginTable( L"EQIP_POSITION_RELATIVE_STAT_TABLE" ) != E_FAIL )
	{
		int iTableIndex = 1;
		while( luaManager.BeginTable( iTableIndex  ) != E_FAIL )
		{
			CXSLUnit::EQIP_POSITION eEqipPosition = CXSLUnit::EP_NONE;

			LUA_GET_VALUE_ENUM( luaManager,		TDT_TYPE,		eEqipPosition,		CXSLUnit::EQIP_POSITION,		CXSLUnit::EP_NONE );
			if( CXSLUnit::EP_NONE == eEqipPosition )
			{
				luaManager.EndTable();
				START_LOG( cerr, L"아이템 장착 위치 정보가 이상합니다." )
					<< END_LOG;
				break;
			}

			KCharStatData kStatData;
			LUA_GET_VALUE( luaManager,		TDT_ATK_PHYSIC,		kStatData.m_fAtkPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_PHYSIC,		kStatData.m_fDefPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_ATK_MAGIC,		kStatData.m_fAtkMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_MAGIC,		kStatData.m_fDefMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_HP,				kStatData.m_fBaseHP,		0.f );

			m_mapEqipStatDataTable.insert( std::make_pair( eEqipPosition, kStatData ) );

			++iTableIndex;
			luaManager.EndTable();
		}

		luaManager.EndTable();
	}

	// TRANSWEAPON
	s_mapTransEqipStat.clear();
	if( luaManager.BeginTable( L"TRANSCENDENTAL_EQIP_POSITION_RELATIVE_STAT_TABLE" ) != E_FAIL )
	{
		int iTableIndex = 1;
		while( luaManager.BeginTable( iTableIndex  ) != E_FAIL )
		{
			CXSLUnit::EQIP_POSITION eEqipPosition = CXSLUnit::EP_NONE;

			LUA_GET_VALUE_ENUM( luaManager,		TDT_TYPE,		eEqipPosition,		CXSLUnit::EQIP_POSITION,		CXSLUnit::EP_NONE );
			if( CXSLUnit::EP_NONE == eEqipPosition )
			{
				luaManager.EndTable();
				START_LOG( cerr, L"아이템 장착 위치 정보가 이상합니다." )
					<< END_LOG;
				break;
			}

			KCharStatData kStatData;
			LUA_GET_VALUE( luaManager,		TDT_ATK_PHYSIC,		kStatData.m_fAtkPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_PHYSIC,		kStatData.m_fDefPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_ATK_MAGIC,		kStatData.m_fAtkMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_MAGIC,		kStatData.m_fDefMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_HP,				kStatData.m_fBaseHP,		0.f );

			s_mapTransEqipStat.insert( std::make_pair( eEqipPosition, kStatData ) );

			++iTableIndex;
			luaManager.EndTable();
		}

		luaManager.EndTable();
	}

	// 캐릭터별 능력치
	if( luaManager.BeginTable( L"CHARACTER_RELATIVE_STAT_TABLE" ) != E_FAIL )
	{
		int iTableIndex = 1;
		while( luaManager.BeginTable( iTableIndex  ) != E_FAIL )
		{
			CXSLUnit::UNIT_TYPE eUnitType = CXSLUnit::UT_NONE;

			LUA_GET_VALUE_ENUM( luaManager,		TDT_TYPE,		eUnitType,		CXSLUnit::UNIT_TYPE,		CXSLUnit::UT_NONE );
			if( CXSLUnit::UC_NONE == eUnitType )
			{
				luaManager.EndTable();
				START_LOG( cerr, L"유닛 타입 정보가 이상합니다." )
					<< END_LOG;
				break;
			}

			KCharStatData kStatData;
			LUA_GET_VALUE( luaManager,		TDT_ATK_PHYSIC,		kStatData.m_fAtkPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_PHYSIC,		kStatData.m_fDefPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_ATK_MAGIC,		kStatData.m_fAtkMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_MAGIC,		kStatData.m_fDefMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_HP,				kStatData.m_fBaseHP,		0.f );

			m_mapCharStatDataTable.insert( std::make_pair( eUnitType, kStatData ) );

			++iTableIndex;
			luaManager.EndTable();
		}

		luaManager.EndTable();
	}

	// 2차 전직별 능력치( 2차전직이 아니라면 캐릭터별 능력치 사용 )
	if( luaManager.BeginTable( L"SECOND_CLASS_RELATIVE_STAT_TABLE" ) != E_FAIL )
	{
		int iTableIndex = 1;
		while( luaManager.BeginTable( iTableIndex  ) != E_FAIL )
		{
			CXSLUnit::UNIT_CLASS eUnitClass = CXSLUnit::UC_NONE;

			LUA_GET_VALUE_ENUM( luaManager,		TDT_TYPE,		eUnitClass,		CXSLUnit::UNIT_CLASS,		CXSLUnit::UC_NONE );
			if( CXSLUnit::UT_NONE == eUnitClass )
			{
				luaManager.EndTable();
				START_LOG( cerr, L"유닛 클래스 정보가 이상합니다." )
					<< END_LOG;
				break;
			}

			KCharStatData kStatData;
			LUA_GET_VALUE( luaManager,		TDT_ATK_PHYSIC,		kStatData.m_fAtkPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_PHYSIC,		kStatData.m_fDefPhysic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_ATK_MAGIC,		kStatData.m_fAtkMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_DEF_MAGIC,		kStatData.m_fDefMagic,		0.f );
			LUA_GET_VALUE( luaManager,		TDT_HP,				kStatData.m_fBaseHP,		0.f );

			m_mapClassStatDataTable.insert( std::make_pair( eUnitClass, kStatData ) );

			++iTableIndex;
			luaManager.EndTable();
		}

		luaManager.EndTable();
	}	

	return true;
}

const CXSLCharacterStatTable::KCharStatData* CXSLCharacterStatTable::GetUnitTypeStatData( IN const int iUnitType ) const
{
	std::map< int, KCharStatData >::const_iterator mit;
	mit = m_mapCharStatDataTable.find( iUnitType );
	if( mit == m_mapCharStatDataTable.end() )
	{
		START_LOG( cerr, L"유닛 타입 정보가 없습니다." )
			<< BUILD_LOG( iUnitType )
			<< END_LOG;
		return NULL;
	}
	
	return &mit->second;
}

const CXSLCharacterStatTable::KCharStatData* CXSLCharacterStatTable::GetUnitClassStatData( IN const int iUnitClass ) const
{
	std::map< int, KCharStatData >::const_iterator mit;
	mit = m_mapClassStatDataTable.find( iUnitClass );
	if( mit == m_mapClassStatDataTable.end() )
	{
		START_LOG( cerr, L"유닛 클래스 정보가 없습니다." )
			<< BUILD_LOG( iUnitClass )
			<< END_LOG;
		return NULL;
	}

	return &mit->second;
}

const CXSLCharacterStatTable::KCharStatData* CXSLCharacterStatTable::GetEqipStatData( IN const int iEqipPosition ) const
{
	std::map< int, KCharStatData >::const_iterator mit;
	mit = m_mapEqipStatDataTable.find( iEqipPosition );
	if( mit == m_mapEqipStatDataTable.end() )
	{
		START_LOG( cerr, L"장착 위치 정보가 없습니다." )
			<< BUILD_LOG( iEqipPosition )
			<< END_LOG;
		return NULL;
	}

	return &mit->second;
}

const CXSLCharacterStatTable::KCharStatData* CXSLCharacterStatTable::GetAData( IN const int iUnitType, IN const int iUnitClass ) const
{
	if( CXSLUnit::IsSecondChangeJob( static_cast<CXSLUnit::UNIT_CLASS>(iUnitClass) ) == true )
	{
		return GetUnitClassStatData( iUnitClass );
	}
	else
	{
		return GetUnitTypeStatData( iUnitType );
	}
}

bool CXSLCharacterStatTable::CalcCommonItemStat( IN const CXSLItem::ItemTemplet* pItemTemplet, 
												 IN const char cUnitType, 
												 IN const unsigned char cUnitClass, 
												 IN const KStatRelationLevel& kAddStatRelLevel,
												 OUT KStat& kCommonItemStat ) const
{
	//A = 현재 캐릭터 또는 현재 2차 전직 캐릭터의 기본 능력치(테이블 존재) unitclass, unittype
	const KCharStatData* pAData = GetAData( cUnitType, cUnitClass );
	if( IS_NULL( pAData ) )
	{
		START_LOG( cerr, L"A 정보를 구하지 못했습니다." )
			<< BUILD_LOGc( cUnitType )
			<< BUILD_LOGc( cUnitClass )
			<< END_LOG;
		return false;
	}

	//B = 기본 캐릭터의 능력치(테이블 존재) unittype
	const KCharStatData* pBData = GetUnitTypeStatData( cUnitType );
	if( IS_NULL( pBData ) )
	{
		START_LOG( cerr, L"B 정보를 구하지 못했습니다." )
			<< BUILD_LOGc( cUnitType )
			<< END_LOG;
		return false;
	}

	//C = 부위별 능력치 연산 상수(테이블 존재) eqip_position
	const KCharStatData* pCData = GetEqipStatData( pItemTemplet->m_EqipPosition );
	if( pItemTemplet->m_UseLevel >= 70 && CXSLUnit::IsSecondChangeJob( static_cast<CXSLUnit::UNIT_CLASS>(cUnitClass) ) )	// TRANSWEAPON
	{
		std::map< int, KCharStatData >::const_iterator mitT = s_mapTransEqipStat.find( pItemTemplet->m_EqipPosition );
		if( mitT != s_mapTransEqipStat.end() ) pCData = &mitT->second;
	}
	if( IS_NULL( pBData ) )
	{
		START_LOG( cerr, L"C 정보를 구하지 못했습니다." )
			<< BUILD_LOGc( pItemTemplet->m_EqipPosition )
			<< END_LOG;
		return false;
	}

	KStatRelationLevel kStatRelLevel = kAddStatRelLevel;
	kStatRelLevel.m_fBaseHPRelLV	+= static_cast<float>(pItemTemplet->m_kStatRelationLevel.m_byBaseHPRelLV);
	kStatRelLevel.m_fAtkPhysicRelLV	+= static_cast<float>(pItemTemplet->m_kStatRelationLevel.m_byAtkPhysicRelLV);
	kStatRelLevel.m_fAtkMagicRelLV	+= static_cast<float>(pItemTemplet->m_kStatRelationLevel.m_byAtkMagicRelLV);
	kStatRelLevel.m_fDefPhysicRelLV	+= static_cast<float>(pItemTemplet->m_kStatRelationLevel.m_byDefPhysicRelLV);
	kStatRelLevel.m_fDefMagicRelLV	+= static_cast<float>(pItemTemplet->m_kStatRelationLevel.m_byDefMagicRelLV);

	// stat계산
	kCommonItemStat.m_iBaseHP	 = CalcHPStat( pAData->m_fBaseHP, 
											   pBData->m_fBaseHP, 
											   pCData->m_fBaseHP, 
											   static_cast<float>(pItemTemplet->m_UseLevel), 
											   kStatRelLevel.m_fBaseHPRelLV
											   );

	kCommonItemStat.m_iAtkPhysic = CalcAtkDefStat( pAData->m_fAtkPhysic, 
													pBData->m_fAtkPhysic, 
													pCData->m_fAtkPhysic, 
													static_cast<float>(pItemTemplet->m_UseLevel), 
													kStatRelLevel.m_fAtkPhysicRelLV
													);

	kCommonItemStat.m_iAtkMagic = CalcAtkDefStat( pAData->m_fAtkMagic, 
													pBData->m_fAtkMagic, 
													pCData->m_fAtkMagic, 
													static_cast<float>(pItemTemplet->m_UseLevel), 
													kStatRelLevel.m_fAtkMagicRelLV
													);

	kCommonItemStat.m_iDefPhysic = CalcAtkDefStat( pAData->m_fDefPhysic, 
													pBData->m_fDefPhysic, 
													pCData->m_fDefPhysic, 
													static_cast<float>(pItemTemplet->m_UseLevel), 
													kStatRelLevel.m_fDefPhysicRelLV
													);

	kCommonItemStat.m_iDefMagic = CalcAtkDefStat( pAData->m_fDefMagic, 
													pBData->m_fDefMagic, 
													pCData->m_fDefMagic, 
													static_cast<float>(pItemTemplet->m_UseLevel), 
													kStatRelLevel.m_fDefMagicRelLV
													);

	return true;
}

int	CXSLCharacterStatTable::CalcAtkDefStat( IN const float fSecondJobStat, IN const float fUnitTypeStat, IN const float fEquipPosStat, IN const float fUseLevel, IN const float fItemAddLv ) const
{
	//①물리/마법 공격력 + 물리/마법 방어력 부위별 능력치 연산 수식
	//= ROUND((C*[{A+A*(D+E-1)*0.15}-[(B*0.8)+0.15*{B*(D+E-1)*0.15}]]),0)   --소수점 1자리 반올림 연산.	

	// 2차전직 능력치 계산
	float fCal1 = fSecondJobStat + fSecondJobStat * ( fUseLevel + fItemAddLv - 1.f ) * 0.15f;

	// 기본 캐릭터 능력치 계산
	float fCal2 = fUnitTypeStat * 0.8f;
	float fCal3 = fUnitTypeStat * ( fUseLevel + fItemAddLv - 1.f ) * 0.0225f;

	// 아이템 부위 능력치 계산
	float fCal4 = fEquipPosStat * ( fCal1 - fCal2 - fCal3 );

	// 반올림해서 반환
	return static_cast<int>( ::floor( fCal4 + 0.5f ) );
}

int	CXSLCharacterStatTable::CalcHPStat( IN const float fSecondJobStat, IN const float fUnitTypeStat, IN const float fEquipPosStat, IN const float fUseLevel, IN const float fItemAddLv ) const
{
	// STATTABLE2 2026-11-22 (user: adopt the newer stat table): the newer client's CalculateHPStat
	// floor( C * E/10 * ( A + A*(D-1)*0.17 - B - B*(D-1)*0.17 ) * B/A * 1.1 + 0.5 )  (A = job class, B = unit type,
	// C = part modifier, D = use level, E = item level offset) - base classes (A == B) get no HP from gear, as on elwiki
	if( fSecondJobStat <= 0.f ) return 0;
	const float fCal = fEquipPosStat * fItemAddLv / 10.f * ( fSecondJobStat + fSecondJobStat * ( fUseLevel - 1.f ) * 0.17f - fUnitTypeStat - fUnitTypeStat * ( fUseLevel - 1.f ) * 0.17f ) * fUnitTypeStat / fSecondJobStat * 1.1f;
	return static_cast<int>( ::floor( fCal + 0.5f ) );
#if 0	// STATTABLE2: the 2014 formula
	//②HP 부위별 능력치 연산 수식
	//= ROUND((C*(E*[{A+A*(D-1)*0.15}-[(B*0.8)+0.15*{B*(D-1)*0.15}]])),0)   --소수점 1자리 반올림 연산.

	// 2차전직 능력치 계산
	float fCal1 = fSecondJobStat + fSecondJobStat * ( fUseLevel - 1.f ) * 0.15f;

	// 기본 캐릭터 능력치 계산
	float fCal2 = fUnitTypeStat;
	float fCal3 = fUnitTypeStat * ( fUseLevel - 1.f ) * 0.15f;

	// 아이템 레벨 능력치 계산
	float fCal4 = ( fItemAddLv / 10 ) * ( fCal1 - fCal2 - fCal3 );

	// 아이템 부위 능력치 계산
	float fCal5 = fEquipPosStat * fCal4;

	// 반올림해서 반환gpd
	return static_cast<int>( ::floor( fCal5 + 0.5 ) );
#endif
}


#endif SERV_NEW_ITEM_SYSTEM_2013_05
//}}

// STARTSCALE 2026-12-01 (user): starter (Beginner's Cobo) gear scales with character level: item.lua value at Lv1 -> half of a Void-tier
// item (use level 95, relation level +25, transcendental part modifier for 2nd / 3rd jobs) at Lv99. Same rule as the client
// (X2ItemStatCalculator.cpp). tools_local\items_import\code_startscale.py
static const int s_aiRiftStarter[] = { 111094, 111095, 111096, 111097, 111098, 111099, 111100, 111101, 111102, 111103, 111104, 111105, 111106, 111107, 111108, 111109, 111110, 111111, 111112, 111113, 111114, 111115, 111116, 111117, 111118, 112700, 112701, 112702, 112703, 112704, 112985, 112986, 112987, 112988, 112989, 112991, 112992, 112993, 112994, 112995, 113300, 113301, 113302, 113303, 113304, 113306, 113307, 113308, 113309, 113310, 113312, 113313, 113314, 113315, 113316, 118138, 118139, 118140, 118141, 118142, 118193, 118194, 118195, 118196, 118197, 118324, 118325, 118326, 118327, 118328, 131641, 131642, 131643, 131644, 131645 };
bool RiftStarterStat( const CXSLItem::ItemTemplet* pT, char cUnitType, unsigned char cUnitClass, int iLevel, KStat& kOut )
{
	if( NULL == pT || false == std::binary_search( s_aiRiftStarter, s_aiRiftStarter + sizeof( s_aiRiftStarter ) / sizeof( int ), pT->m_ItemID ) ) return false;
	const CXSLCharacterStatTable* pTab = SiCXSLCharacterStatTable();
	const CXSLCharacterStatTable::KCharStatData* pA = pTab->GetAData( cUnitType, cUnitClass );
	const CXSLCharacterStatTable::KCharStatData* pB = pTab->GetUnitTypeStatData( cUnitType );
	const CXSLCharacterStatTable::KCharStatData* pC = pTab->GetEqipStatData( pT->m_EqipPosition );
	if( NULL == pA || NULL == pB || NULL == pC ) return false;
	if( CXSLUnit::IsSecondChangeJob( static_cast<CXSLUnit::UNIT_CLASS>( cUnitClass ) ) )
	{
		std::map< int, CXSLCharacterStatTable::KCharStatData >::const_iterator mitT = s_mapTransEqipStat.find( pT->m_EqipPosition );
		if( mitT != s_mapTransEqipStat.end() ) pC = &mitT->second;
	}
	const float t = ( ( iLevel < 1 ? 1 : ( iLevel > 99 ? 99 : iLevel ) ) - 1 ) / 98.f;
	const float vHP = (float) pTab->CalcHPStat( pA->m_fBaseHP, pB->m_fBaseHP, pC->m_fBaseHP, 95.f, 25.f );
	const float vAP = (float) pTab->CalcAtkDefStat( pA->m_fAtkPhysic, pB->m_fAtkPhysic, pC->m_fAtkPhysic, 95.f, 25.f );
	const float vAM = (float) pTab->CalcAtkDefStat( pA->m_fAtkMagic, pB->m_fAtkMagic, pC->m_fAtkMagic, 95.f, 25.f );
	const float vDP = (float) pTab->CalcAtkDefStat( pA->m_fDefPhysic, pB->m_fDefPhysic, pC->m_fDefPhysic, 95.f, 25.f );
	const float vDM = (float) pTab->CalcAtkDefStat( pA->m_fDefMagic, pB->m_fDefMagic, pC->m_fDefMagic, 95.f, 25.f );
	kOut.Init();
	kOut.m_iBaseHP		= (int) floor( pT->m_Stat.m_fBaseHP	+ ( 0.5f * vHP - pT->m_Stat.m_fBaseHP )	* t + 0.5f );
	kOut.m_iAtkPhysic	= (int) floor( pT->m_Stat.m_fAtkPhysic	+ ( 0.5f * vAP - pT->m_Stat.m_fAtkPhysic )	* t + 0.5f );
	kOut.m_iAtkMagic	= (int) floor( pT->m_Stat.m_fAtkMagic	+ ( 0.5f * vAM - pT->m_Stat.m_fAtkMagic )	* t + 0.5f );
	kOut.m_iDefPhysic	= (int) floor( pT->m_Stat.m_fDefPhysic	+ ( 0.5f * vDP - pT->m_Stat.m_fDefPhysic )	* t + 0.5f );
	kOut.m_iDefMagic	= (int) floor( pT->m_Stat.m_fDefMagic	+ ( 0.5f * vDM - pT->m_Stat.m_fDefMagic )	* t + 0.5f );
	return true;
}
