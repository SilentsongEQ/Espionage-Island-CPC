; Espionage Island (Adventure D)
; Amstrad CPC | Annotated Z80 disassembly
;
; Original game by Charles Cecil (Artic Computing).
; Author reference: https://en.wikipedia.org/wiki/Charles_Cecil
; Amstrad CPC conversion credited in-game to Dollarsoft (1985).
; Disassembly by ANDY PRICE, November 2026.
; GitHub: https://github.com/SilentsongEQ/Espionage-Island-CPC
;
; Game introduction (adapted from the ZX Spectrum cassette sleeves)
; You are on a reconnaissance mission over an enemy island in the South
; Atlantic when enemy fire knocks out an engine. Survive the emergency,
; evade capture, and return with the secret hidden on the island.
;
; Source image: game region $5BCC-$9F2D from a running CPC snapshot.
; DB directives include data and bytes not classified as instructions.
; Entry point: INIT: ($5E2C).
; Build with SjASMPlus.

ORG $5BCC

MAX_HELD_ITEMS EQU $06 ; GET and REMOVE reject this exact count
SAVE_FIRST_RECORD_BYTES EQU $002B ; Write from $5E06 through $5E30
RESTORE_FIRST_RECORD_BYTES EQU $0029 ; Read into $5E06 through $5E2E
CASSETTE_ITEM_RECORD_BYTES EQU $0032 ; 49 working object locations plus the $FF sentinel
LINE_EDIT_DELETE_CODE EQU $0C ; Character code checked by READ_LINE for deletion

; Rule bytecode constants. These are byte values rather than addresses.
RULE_LIST_END EQU $FF
OBJECT_ID_TEXT EQU $00
OBJECT_ID_PACKED_PARACHUTE EQU $01
OBJECT_ID_AIRCRAFT_LEVER EQU $02
OBJECT_ID_MATCH EQU $03
OBJECT_ID_BRANCH EQU $04
OBJECT_ID_GUARD EQU $05
OBJECT_ID_BOAT EQU $06
OBJECT_ID_ROPE EQU $07
OBJECT_ID_NATIVE_WOMAN EQU $08
OBJECT_ID_PLASTIC_EXPLOSIVE EQU $09
OBJECT_ID_STARTER_BUTTON EQU $0A
OBJECT_ID_PEDAL EQU $0B
OBJECT_ID_CONTROL_SWITCH_12 EQU $0C
OBJECT_ID_CONTROL_SWITCH_13 EQU $0D
OBJECT_ID_LANDING_LIGHT_ON EQU $0E
OBJECT_ID_LANDING_LIGHT_OFF EQU $0F
OBJECT_ID_LUCKY_BEADS EQU $10
OBJECT_ID_TANK EQU $11
OBJECT_ID_SMALL_HOLE_IN_PANEL EQU $12
OBJECT_ID_PEN_LIGHT_TORCH EQU $13
OBJECT_ID_GUN EQU $14
OBJECT_ID_KNIFE EQU $15
OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK EQU $16
OBJECT_ID_BRIEFCASE EQU $17
OBJECT_ID_SECRET_PLANS EQU $18
OBJECT_ID_FOUR_NUMBER_SAFE EQU $19
OBJECT_ID_COLONEL_WORKING EQU $1A
OBJECT_ID_GUARD_27 EQU $1B
OBJECT_ID_FLIGHT_OPERATOR EQU $1C
OBJECT_ID_CUPBOARD EQU $1D
OBJECT_ID_DEAD_FLIGHT_OPERATOR EQU $1E
OBJECT_ID_SIGN EQU $1F
OBJECT_ID_OPEN_SAFE EQU $20
OBJECT_ID_OPEN_PARACHUTE EQU $21
OBJECT_ID_STICK_MAKING_A_BRIDGE EQU $22
OBJECT_ID_LARGE_ROCK_WITH_AN_INSET_GRIP EQU $23
OBJECT_ID_ROPE_ATTACHED_TO_TRUCK EQU $24
OBJECT_ID_ROPE_ATTACHED_TO_TRUCK_AND_ROCK EQU $25
OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 EQU $26
OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 EQU $27
OBJECT_ID_LANDING_LIGHT_WITH_DYNAMITE_IN_IT EQU $28
OBJECT_ID_DOOR_TO_SOUTH EQU $29
OBJECT_ID_STARTING_LEVER EQU $2A
OBJECT_ID_DEAD_GUARD_43 EQU $2B
OBJECT_ID_DEAD_GUARD_44 EQU $2C
OBJECT_ID_DEAD_COLONEL EQU $2D
OBJECT_ID_OPEN_BRIEFCASE EQU $2E
OBJECT_ID_OPEN_CUPBOARD EQU $2F
OBJECT_ID_COLONELS_JACKET EQU $30
VAR_ID_GAME_VARIABLES EQU $00
VAR_ID_HELD_COUNT EQU $01
VAR_ID_SLOT_02 EQU $02
VAR_ID_BOAT_JOURNEY_ACTIVE EQU $03
VAR_ID_TURN_EVENT_COUNTER EQU $04
VAR_ID_BRANCH_BRIDGE_BUILT EQU $05
VAR_ID_TRUCK_ENGINE_RUNNING EQU $06
VAR_ID_TUNNEL_ROCK_CLEARED EQU $07
VAR_ID_ROCK_TRUCK_ROPE_CONNECTED EQU $08
VAR_ID_LANDING_LIGHT_EXPLOSIVE_ARMED EQU $09
VAR_ID_TANK_DIVERTED_TO_LANDING EQU $0A
VAR_ID_SLOT_11 EQU $0B
VAR_ID_SAFE_PROMPT_HANDLED EQU $0C
VAR_ID_SAFE_COMBINATION_PENDING EQU $0D
VAR_ID_COLONEL_REACTION_SHOWN EQU $0E
VAR_ID_FLIGHT_OPERATOR_SURPRISE_SHOWN EQU $0F
VAR_ID_FLIGHT_OPERATOR_REMOVED EQU $10
VAR_ID_COLONEL_JACKET_WORN_LATCH EQU $11
VAR_ID_PARACHUTE_EXIT_SAFE EQU $12
VAR_ID_SLOT_19 EQU $13
VAR_ID_SLOT_20 EQU $14
VAR_ID_SLOT_21 EQU $15
VAR_ID_SLOT_22 EQU $16
VAR_ID_SLOT_23 EQU $17
VAR_ID_SLOT_24 EQU $18
VAR_ID_SLOT_25 EQU $19
VAR_ID_SLOT_26 EQU $1A
VAR_ID_SLOT_27 EQU $1B
VAR_ID_SLOT_28 EQU $1C
VAR_ID_SLOT_29 EQU $1D
MSG_ID_AIRCRAFT_DOOR_OPENS EQU $01
MSG_ID_FATAL_FALL_WITHOUT_PARACHUTE EQU $02
MSG_ID_CANNOT_MOVE_OR_SEE EQU $03
MSG_ID_OBJECT_TOO_BIG EQU $04
MSG_ID_AIRCRAFT_WRECKAGE_EXPLODES EQU $05
MSG_ID_FEEL_HIDDEN_STRING EQU $06
MSG_ID_LUCKY_BEADS_FALL_OUT EQU $07
MSG_ID_WOMAN_TRADES_BEADS_FOR_KNIFE EQU $08
MSG_ID_AIRCRAFT_CRASHES_INTO_FOREST EQU $09
MSG_ID_PARACHUTE_OPENS EQU $0A
MSG_ID_HUSBANDS_SPEAR_ENDING EQU $0B
MSG_ID_GUARD_PATROLS_TO_SOUTH EQU $0C
MSG_ID_GUARD_FOLLOWS_AND_SHOOTS EQU $0D
MSG_ID_ASK_ATTACK_TARGET EQU $0E
MSG_ID_GUARD_DIES_AND_DROPS_EQUIPMENT EQU $0F
MSG_ID_EMPTY EQU $10
MSG_ID_GUARDS_HUT_GRAFFITI EQU $11
MSG_ID_PLAYER_IN_BOAT EQU $12
MSG_ID_ASK_TO_PUSH_OFF EQU $13
MSG_ID_BOAT_DRIFTS_TO_HALT EQU $14
MSG_ID_ASK_TO_GET_OUT_OF_BOAT EQU $15
MSG_ID_EMPTY_BOAT_FLOATS_DOWNSTREAM EQU $16
MSG_ID_DOWNSTREAM_HELICOPTER_ENDING EQU $17
MSG_ID_SWAMP_DROWNING EQU $18
MSG_ID_LEDGE_TOO_HIGH EQU $19
MSG_ID_ERODED_BANK_UNSAFE_CROSSING EQU $1A
MSG_ID_BRANCH_STUCK_IN_MUD EQU $1B
MSG_ID_BRANCH_FORMS_BRIDGE EQU $1C
MSG_ID_BRIDGE_WOBBLY_BUT_SAFE EQU $1D
MSG_ID_SAFE_TUMBLE_DOWN_ROCK_FACE EQU $1E
MSG_ID_ROCK_TOO_STEEP EQU $1F
MSG_ID_TRUCK_ENGINE_STARTS EQU $20
MSG_ID_TRUCK_ENGINE_STOPS EQU $21
MSG_ID_TRUCK_ENGINE_AUDIBLE EQU $22
MSG_ID_MATCH_LIGHTS_AND_DIES EQU $23
MSG_ID_ASK_ROPE_ATTACHMENT_TARGET EQU $24
MSG_ID_UNPOWERED_PEDAL_MOVES EQU $25
MSG_ID_TRUCK_MOVES_WITHOUT_ROPE EQU $26
MSG_ID_TRUCK_PULLS_ROCK_AWAY EQU $27
MSG_ID_TUNNEL_TO_SOUTH EQU $28
MSG_ID_WALKED_INTO_TUNNEL_ROCK EQU $29
MSG_ID_TUNNEL_DARK_AND_DAMP EQU $2A
MSG_ID_SIGN_DANGER_BELOW EQU $2B
MSG_ID_CONTROL_SWITCH_CLICKS EQU $2C
MSG_ID_LANDING_BULB_BREAKS EQU $2D
MSG_ID_ASK_TARGET_CONTAINER EQU $2E
MSG_ID_LANDING_BULB_IN_WAY EQU $2F
MSG_ID_LANDING_LIGHT_EXPLOSION_ENDING EQU $30
MSG_ID_TANK_DIVERTED_BY_EXPLOSION EQU $31
MSG_ID_PATROLLING_TANK_TO_SOUTH EQU $32
MSG_ID_TANK_SHELL_ENDING EQU $33
MSG_ID_PLATFORM_DOOR_SLIDES_OPEN EQU $34
MSG_ID_ASK_TO_ENTER_SAFE_COMBINATION EQU $35
MSG_ID_ASK_FOR_FOUR_SAFE_DIGITS EQU $36
MSG_ID_SAFE_DOOR_OPENS EQU $37
MSG_ID_SAFE_STAYS_CLOSED EQU $38
MSG_ID_PLANS_DESCRIBE_INVASION EQU $39
MSG_ID_COLONEL_LOOKS_UP_IN_SURPRISE EQU $3A
MSG_ID_COLONEL_SHOOTS_PLAYER EQU $3B
MSG_ID_TARGET_FALLS_DYING EQU $3C
MSG_ID_GUARD_SHOOTS_PLAYER EQU $3D
MSG_ID_NPC_SALUTES_PLAYER EQU $3E
MSG_ID_FLIGHT_OPERATOR_LOOKS_UP_IN_HORROR EQU $3F
MSG_ID_FLIGHT_OPERATOR_ESCAPES EQU $40
MSG_ID_HELICOPTER_CRASHES_INTO_CEILING EQU $41
MSG_ID_HELICOPTER_TAKES_OFF_AS_CEILING_OPENS EQU $42
MSG_ID_CARRIER_SIGHTED_TO_SOUTH EQU $43
MSG_ID_HELICOPTER_LOST_IN_CLOUD EQU $44
MSG_ID_HARRIERS_LAUNCHED_FROM_CARRIER EQU $45
MSG_ID_HARRIER_PILOT_WAVES EQU $46
MSG_ID_HARRIER_MISSILE_ENDING EQU $47
MSG_ID_CARRIER_DECK_CHEERING EQU $48
MSG_ID_BRIEFCASE_REVEALS_SECRET_PLANS EQU $49
MSG_ID_MISSION_SUCCESS EQU $4A
MSG_ID_CAPTAIN_REPORTS_MISSION_FAILURE EQU $4B
MSG_ID_CANNOT_MOVE_OR_SEE_TYPO_VARIANT EQU $4C
MSG_ID_ANTI_AIRCRAFT_GUN_ENDING EQU $4D
MSG_ID_HIT_HEAD_ON_FUSELAGE EQU $4E
MSG_ID_PARACHUTE_SMOTHERING EQU $4F
MSG_ID_HINT_NO_SMOKING EQU $50
MSG_ID_HINT_DONT_BE_A_HERO EQU $51
MSG_ID_HINT_KEEP_TRUCKING EQU $52
MSG_ID_HINT_WOMAN_WANTS_PRESENT EQU $53
MSG_ID_HINT_ROUGH_SEA EQU $54
MSG_ID_HINT_BE_CAREFUL EQU $55
MSG_ID_HINT_DONT_SHOOT EQU $56
MSG_ID_HINT_WASTE_HIM EQU $57
MSG_ID_HINT_DRAW_A_MAP EQU $58
MSG_ID_GROUND_APPROACHING_FAST EQU $59
MSG_ID_TOO_DARK_TO_SEE EQU $5A
MSG_ID_INTERESTING_DARK_CORNER EQU $5B
MSG_ID_MINE_SHAFT_UNDER_ROCK EQU $5C
MSG_ID_WARNING_SHEER_SLOPE EQU $5D
MSG_ID_SIGN_LANDING_LIGHT EQU $5E
MSG_ID_NOTHING_SPECIAL EQU $5F
MSG_ID_PLANE_ABOUT_TO_CRASH EQU $60
MSG_ID_ROCK_CELL_NO_WAY_OUT EQU $61
COND_OP_ROOM EQU $00
COND_OP_HERE EQU $01
COND_OP_REFRESH_BELOW_THRESHOLD EQU $02
COND_OP_AWAY EQU $03
COND_OP_WORN EQU $04
COND_OP_FLAG_SET EQU $05
COND_OP_VARIABLE EQU $06
COND_OP_FLAG_CLEAR EQU $07
COND_OP_HELD EQU $08
ACT_OP_INVENTORY EQU $00
ACT_OP_REMOVE EQU $01
ACT_OP_GET EQU $02
ACT_OP_DROP EQU $03
ACT_OP_WEAR EQU $04
ACT_OP_MESSAGE EQU $05
ACT_OP_REDESCRIBE EQU $06
ACT_OP_AUTO EQU $07
ACT_OP_GOTO EQU $08
ACT_OP_SET_FLAG EQU $09
ACT_OP_CLEAR_FLAG EQU $0A
ACT_OP_SWAP EQU $0B
ACT_OP_END_GAME EQU $0C
ACT_OP_OK EQU $0D
ACT_OP_QUIT EQU $0E
ACT_OP_SET_VARIABLE EQU $0F
ACT_OP_CREATE EQU $10
ACT_OP_DESTROY EQU $11
ACT_OP_ADD_SCORE EQU $12
ACT_OP_SCORE EQU $13
ACT_OP_RESTART_AUTO_RULES_14 EQU $14
ACT_OP_TELL EQU $15
ACT_OP_RESTART_AUTO_RULES_16 EQU $16
ACT_OP_RESTART_AUTO_RULES_17 EQU $17
ACT_OP_RESTART_AUTO_RULES_18 EQU $18

; Movement byte constants: direction tokens, terminator and room numbers.
; ROOM_ID_* is a byte value; ROOM_* labels point to description text.
DIR_UP EQU $01 ; Direction command token
DIR_DOWN EQU $02 ; Direction command token
DIR_NORTH EQU $03 ; Direction command token
DIR_SOUTH EQU $04 ; Direction command token
DIR_EAST EQU $05 ; Direction command token
DIR_WEST EQU $06 ; Direction command token
MOVEMENT_END EQU $FF ; End of movement list; no destination follows
ROOM_ID_AIRCRAFT EQU $00 ; AN AIRCRAFT
ROOM_ID_GIANT_FOREST EQU $01 ; A GIANT FOREST
ROOM_ID_JUNGLE_CLEARING EQU $02 ; A JUNGLE CLEARING
ROOM_ID_JUNGLE_THICKET EQU $03 ; A JUNGLE THICKET
ROOM_ID_GRASS_PLAIN EQU $04 ; A GRASS PLAIN
ROOM_ID_ERODED_BANK EQU $05 ; AN ERODED BANK
ROOM_ID_ROCKY_SLOPE EQU $06 ; A ROCKY SLOPE
ROOM_ID_STITCHED_SWAMP EQU $07 ; A STICHED SWAMP
ROOM_ID_SINKING_SWAMP_08 EQU $08 ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_MARSH_LAND EQU $09 ; A MARSH LAND
ROOM_ID_SINKING_SWAMP_10 EQU $0A ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_SINKING_SWAMP_11 EQU $0B ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_SINKING_SWAMP_12 EQU $0C ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_SINKING_SWAMP_13 EQU $0D ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_SINKING_SWAMP_14 EQU $0E ; A SINKING SWAMP.YOU ARE SINKING!
ROOM_ID_MINING_GROUND EQU $0F ; A MINING GROUND. ABOVE
ROOM_ID_ROCK_TUNNEL EQU $10 ; A ROCK TUNNEL
ROOM_ID_AUTOMATIC_TIPPER_TRUCK EQU $11 ; AN AUTOMATIC TIPPER TRUCK
ROOM_ID_ROCKY_GROUND EQU $12 ; ROCKY GROUND.THERE IS A ROCK
ROOM_ID_ROCK_CELL EQU $13 ; A ROCK CELL
ROOM_ID_LONG_TUNNEL EQU $14 ; A LONG TUNNEL
ROOM_ID_MINE_ENTRANCE EQU $15 ; A MINE ENTRANCE
ROOM_ID_OPEN_CLEARING EQU $16 ; AN OPEN CLEARING
ROOM_ID_BURNT_BUSHES EQU $17 ; BURNT BUSHES
ROOM_ID_AIRCRAFT_WRECKAGE EQU $18 ; AN AIRCRAFT WRECKAGE
ROOM_ID_GUARDED_CLEARING EQU $19 ; A GUARDED CLEARING
ROOM_ID_GUARDS_HUT EQU $1A ; A GUARDS HUT
ROOM_ID_DRIED_RIVER_BED EQU $1B ; A DRIED RIVER BED
ROOM_ID_JUNGLE_TRAIL EQU $1C ; A JUNGLE TRAIL
ROOM_ID_RIVER_BANK EQU $1D ; A RIVER BANK
ROOM_ID_MOUNTAIN_SHELTER EQU $1E ; A MOUNTAIN SHELTER
ROOM_ID_OPEN_SEA_AND_ARE_DRIFTING EQU $1F ; OPEN SEA AND ARE DRIFTING
ROOM_ID_LANDING_CLEARING EQU $20 ; A LANDING CLEARING
ROOM_ID_ROCKY_PLAIN EQU $21 ; A ROCKY PLAIN
ROOM_ID_CONTROL_HUT EQU $22 ; A CONTROL HUT
ROOM_ID_ROCKY_SLOPE_35 EQU $23 ; A ROCKY SLOPE
ROOM_ID_GUARDED_RAVINE EQU $24 ; A GUARDED RAVINE
ROOM_ID_VOLCANO_TOP EQU $25 ; A VOLCANOE TOP
ROOM_ID_METAL_PLATFORM EQU $26 ; A METAL PLATFORM
ROOM_ID_MAIN_CORRIDOR EQU $27 ; A MAIN CORRIDOOR
ROOM_ID_WAITING_ROOM EQU $28 ; A WAITING ROOM
ROOM_ID_SAFE_ROOM EQU $29 ; A SAFE ROOM
ROOM_ID_OFFICE EQU $2A ; AN OFFICE
ROOM_ID_PICTURE_GALLERY EQU $2B ; A PICTURE GALLERY
ROOM_ID_GUARDS_ROOM EQU $2C ; A GUARDS ROOM
ROOM_ID_OPERATING_ROOM EQU $2D ; AN OPERATING ROOM
ROOM_ID_HELIPORT EQU $2E ; A HELIPORT.A HELICOPTER IS ABOVE YOU
ROOM_ID_MESS_ROOM EQU $2F ; A MESS ROOM
ROOM_ID_AIR_ABOVE_VOLCANO EQU $30 ; AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT
ROOM_ID_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN EQU $31 ; AIR ABOVE AN ANTI-AIRCRAFT GUN
ROOM_ID_AIR_ABOVE_THE_SEA_50 EQU $32 ; AIR ABOVE THE SEA
ROOM_ID_AIR_ABOVE_THE_SEA_51 EQU $33 ; AIR ABOVE THE SEA
ROOM_ID_AIR_ABOVE_THE_SEA_52 EQU $34 ; AIR ABOVE THE SEA
ROOM_ID_AIRCRAFT_CARRIER EQU $35 ; AIRCRAFT CARRIER
ROOM_ID_THICK_CLOUD_AND_ARE_LOST EQU $36 ; A THICK CLOUD AND ARE LOST!
ROOM_ID_RIVER_COVE EQU $37 ; A RIVER COVE
ROOM_ID_AIR_ABOVE_THE_LAND_56 EQU $38 ; AIR ABOVE THE LAND
ROOM_ID_AIR_ABOVE_THE_LAND_57 EQU $39 ; AIR ABOVE THE LAND
ROOM_ID_MID_AIR EQU $3A ; MID AIR
ROOM_ID_PARACHUTE_BUNDLE EQU $3B ; A DARK BUNDLE
ROOM_ID_HELICOPTER EQU $3C ; A HELICOPTER

; Parser token values. Several four-character dictionary prefixes can share a token.
TOKEN_GET EQU $0D
TOKEN_DROP EQU $0E
TOKEN_PUSH EQU $0F
TOKEN_PULL_OR_OPEN EQU $10
TOKEN_WEAR EQU $11
TOKEN_FEEL EQU $12
TOKEN_MATCH EQU $13
TOKEN_GIVE EQU $14
TOKEN_ASSAULT_WOMAN EQU $15
TOKEN_THROW EQU $16
TOKEN_READ_OR_LOOK EQU $18
TOKEN_BRIDGE_OR_LAY EQU $19
TOKEN_TIE EQU $1A
TOKEN_SWITCH EQU $1C
TOKEN_INSERT EQU $1D
TOKEN_SHINE EQU $1E
TOKEN_READ_SHADOWED EQU $1F
TOKEN_SHOOT_OR_KILL EQU $20
TOKEN_CUPBOARD EQU $21
TOKEN_SAFE_COMBINATION_2709 EQU $22
TOKEN_PARACHUTE EQU $23
TOKEN_DOOR_OR_LEVER EQU $24
TOKEN_CORD EQU $25
TOKEN_CORNER EQU $26
TOKEN_STRING EQU $27
TOKEN_BEADS EQU $28
TOKEN_GUARD EQU $29
TOKEN_KNIFE EQU $2A
TOKEN_TABLE EQU $2B
TOKEN_ROCK_OR_LEDGE EQU $2C
TOKEN_CREVASSE EQU $2D
TOKEN_BRANCH EQU $2E
TOKEN_TRUCK EQU $2F
TOKEN_STARTER_BUTTON EQU $30
TOKEN_PEDAL EQU $31
TOKEN_BOAT EQU $32
TOKEN_ROPE EQU $33
TOKEN_WOMAN EQU $34
TOKEN_EXPLOSIVE EQU $35
TOKEN_STARTER_BUTTON_SHADOWED EQU $36
TOKEN_PEDAL_SHADOWED EQU $37
TOKEN_SWITCH_SHADOWED EQU $38
TOKEN_LANDING_LIGHT_OR_BULB EQU $39
TOKEN_TANK EQU $3A
TOKEN_PANEL_HOLE EQU $3B
TOKEN_TORCH EQU $3C
TOKEN_GUN EQU $3D
TOKEN_KNIFE_SHADOWED EQU $3E
TOKEN_BRIEFCASE EQU $3F
TOKEN_SECRET_PLANS EQU $40
TOKEN_SAFE EQU $41
TOKEN_COLONEL EQU $42
TOKEN_FLIGHT_OPERATOR EQU $43
TOKEN_HELICOPTER EQU $44
TOKEN_SIGN EQU $45
TOKEN_GRAFFITI EQU $47
TOKEN_ENTER_OR_BOARD EQU $48
TOKEN_YES EQU $49
TOKEN_TO EQU $4A
TOKEN_INTO EQU $4B
TOKEN_INVENTORY EQU $4C
TOKEN_REDESCRIBE EQU $4D
TOKEN_QUIT EQU $4E
TOKEN_NO EQU $4F
TOKEN_JACKET EQU $50
TOKEN_HELP EQU $51
RULE_ANY_TOKEN EQU $FF
KM_WAIT_CHAR EQU $BB06 ; SOFT968 entry 2, PDF page 117: wait for character; A=result, carry set.
TXT_OUTPUT EQU $BB5A ; SOFT968 entry 30: output A as character/control code.
SCR_SET_MODE EQU $BC0E ; SOFT968 entry 90, PDF page 207: A=mode; AF/BC/DE/HL corrupt.
CAS_WRITE EQU $BC9E ; SOFT968 entry 138, PDF page 275: HL=data, DE=length, A=sync; carry reports result.
CAS_READ EQU $BCA1 ; SOFT968 entry 139, PDF page 277: HL=destination, DE=length, A=sync; carry reports result.

; 52 zero bytes at the start of the relocated image, before the captured Spectrum workspace.
RELOCATED_IMAGE_ZERO_PREAMBLE:
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5BCC ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5BDC ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5BEC ................
    DB $00,$00,$00,$00 ; 5BFC ....

; Captured Spectrum-style system variable area, including the pointers to BASIC program and edit text. Most byte meanings are unaudited.
CAPTURED_SPECTRUM_WORKSPACE:
    DB $FF,$00,$21,$30,$FF,$00,$23,$0D,$0D,$23,$05,$00,$00,$00,$16,$15 ; 5C00 ..!0..#..#......
    DB $01,$00,$06,$00,$0B,$00,$01,$00,$01,$00,$06,$00,$10,$00,$00,$00 ; 5C10 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5C20 ................
    DB $00,$00,$00,$00,$00,$00,$00,$3C,$40,$00 ; 5C30 .......<@.

; Spectrum ERR-NR byte. The residual interrupt-style routine compares it with $FF before selecting its return path.
CAPTURED_BASIC_ERROR_NUMBER:
    DB $FF,$CC,$01,$5C,$EA,$5C,$EA,$00,$00,$00,$FF,$FE,$FF,$01,$38,$00 ; 5C3A ...\.\........8.
    DB $00 ; 5C4A .

; Spectrum VARS points directly at the $80 variables terminator. The captured BASIC variables area is empty.
CAPTURED_BASIC_VARIABLES_POINTER:
    DW CAPTURED_BASIC_VARIABLES_END ; 5C4B: $5CFF
    DB $00,$00 ; 5C4D ..

; Spectrum CHANS points to the four captured channel descriptors.
CAPTURED_BASIC_CHANNEL_TABLE_POINTER:
    DW CAPTURED_BASIC_KEYBOARD_CHANNEL ; 5C4F: $5CB6

; Spectrum CURCHL selects the first channel descriptor, K for keyboard.
CAPTURED_BASIC_CURRENT_CHANNEL_POINTER:
    DW CAPTURED_BASIC_KEYBOARD_CHANNEL ; 5C51: $5CB6

; Spectrum PROG pointer, little-endian $5CCB, where the captured tokenized BASIC starts.
CAPTURED_BASIC_PROGRAM_POINTER:
    DW CAPTURED_BASIC_LINE_10_SAVE ; 5C53: $5CCB
    DB $1D,$5D,$CA,$5C ; 5C55 .].\

; Spectrum E_LINE pointer, little-endian $5D00, where the captured tokenized edit line starts.
CAPTURED_BASIC_EDIT_POINTER:
    DW CAPTURED_BASIC_EDIT_LINE ; 5C59: $5D00
    DB $16,$5D,$1C,$5D,$0D,$00 ; 5C5B .].]..

; Spectrum WORKSP word, $5D1E. It follows the captured edit line.
CAPTURED_BASIC_TEMP_WORKSPACE_POINTER:
    DW CAPTURED_BASIC_TEMP_WORKSPACE ; 5C61: $5D1E

; Spectrum STKBOT word, $5D2F. Equal to STKEND in the capture, so the calculator stack is empty.
CAPTURED_BASIC_CALCULATOR_STACK_BASE:
    DW CAPTURED_BASIC_INTEGER_LOAD_ADDRESS ; 5C63: $5D2F

; Spectrum STKEND word, $5D2F, exclusive end of the calculator stack.
CAPTURED_BASIC_CALCULATOR_STACK_END:
    DW CAPTURED_BASIC_INTEGER_LOAD_ADDRESS ; 5C65: $5D2F
    DB $43,$92,$5C,$10,$02,$00,$00,$FE,$FF,$01,$00,$00,$00,$00,$1A,$00 ; 5C67 C.\.............
    DB $00,$8D,$86,$16,$58,$FF,$00,$00,$21,$00,$5B,$21,$17,$A0,$50,$E0 ; 5C77 ....X...!.[!..P.
    DB $50,$21,$03,$21,$17 ; 5C87 P!.!.

; Captured Spectrum SCR-CT scroll countdown location. CPC_PUTCH sets it to $FF before TXT_OUTPUT. The relocation source contains $16 here.
CPC_TEXT_OUTPUT_WORKSPACE_BYTE:
    DB $FF,$38,$00,$38,$00,$00,$00,$00,$00,$00,$00,$00,$00,$14,$00,$00 ; 5C8C .8.8............
    DB $00,$00,$0A,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5C9C ................
    DB $00,$00,$00,$00,$00,$00,$5F,$EA,$FF,$FF ; 5CAC ......_...

; Spectrum keyboard channel descriptor. The two little-endian words are Spectrum ROM output and input routine addresses, followed by K.
CAPTURED_BASIC_KEYBOARD_CHANNEL:
    DW $09F4,$10A8 ; 5CB6: Spectrum ROM handlers
    DB "K"

; Spectrum screen channel descriptor. Output and input routine addresses followed by S.
CAPTURED_BASIC_SCREEN_CHANNEL:
    DW $09F4,$15C4 ; 5CBB: Spectrum ROM handlers
    DB "S"

; Spectrum work-space channel descriptor. Output and input routine addresses followed by R.
CAPTURED_BASIC_WORKSPACE_CHANNEL:
    DW $0F81,$15C4 ; 5CC0: Spectrum ROM handlers
    DB "R"

; Spectrum printer channel descriptor. Output and input routine addresses followed by P.
CAPTURED_BASIC_PRINTER_CHANNEL:
    DW $09F4,$15C4 ; 5CC5: Spectrum ROM handlers
    DB "P"

; Single-byte $80 end marker after the four channel descriptors.
CAPTURED_BASIC_CHANNELS_END:
    DB $80 ; 5CCA: terminator

; Spectrum BASIC line 10, SAVE "Advent D" CODE 23500,17030. The line has a 4-byte header and 36-byte body with token and numeric forms.
CAPTURED_BASIC_LINE_10_SAVE:
    DB $00,$0A,$24,$00,$F8 ; 5CCB ..$..

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven.
CAPTURED_BASIC_TITLE:
    DB $22,"Advent D",$22 ; 5CD0
    DB $AF,$32,$33,$35,$30,$30,$0E,$00,$00,$CC,$5B,$00,$2C,$31,$37,$30 ; 5CDA .23500....[.,170
    DB $33,$30,$0E,$00,$00,$86,$42,$00,$0D ; 5CEA 30....B..

; Spectrum BASIC line 20. The $F9 RANDOMIZE token is followed by literal e40513 and CR. Preserved as captured, with no claim that the resulting line runs.
CAPTURED_BASIC_LINE_20:
    DB $00,$14,$08,$00,$F9,$65,$34,$30,$35,$31,$33,$0D ; 5CF3 .....e40513.

; Single-byte $80 terminator at VARS, directly after the two BASIC lines.
CAPTURED_BASIC_VARIABLES_END:
    DB $80 ; 5CFF: terminator

; Tokenized SAVE edit text pointed to by E_LINE. Its CODE operands are 23500 and 17200.
CAPTURED_BASIC_EDIT_LINE:
    DB $F8,$22,$AF,$22,$AF,$32,$33,$35,$30,$30,$0E,$00,$00,$CC,$5B,$00 ; 5D00 .".".23500....[.
    DB $2C,$31,$37,$32,$30,$30,$0E,$00,$00,$30,$43,$00,$0D,$80 ; 5D10 ,17200...0C...

; Captured range from WORKSP through the byte before STKBOT. The individual temporary bytes have not been decoded.
CAPTURED_BASIC_TEMP_WORKSPACE:
    DB $03,$AF,$20,$20,$20,$20,$20,$20,$20,$20,$20,$30,$43,$CC,$5B,$20 ; 5D1E ..         0C.[ 
    DB $80 ; 5D2E .

; Positive Spectrum five-byte integer form for 23500, matching both captured SAVE CODE addresses. Starts at the empty calculator stack boundary.
CAPTURED_BASIC_INTEGER_LOAD_ADDRESS:
    DB $00,$00 ; 5D2F: positive Spectrum integer
    DW 23500
    DB $00

; Positive Spectrum five-byte integer form for 17200, matching the captured SAVE edit line length.
CAPTURED_BASIC_INTEGER_EDIT_SAVE_LENGTH:
    DB $00,$00 ; 5D34: positive Spectrum integer
    DW 17200
    DB $00
    DB $00,$00,$00,$00,$00,$00,$00,$00 ; 5D39 ........

; Positive Spectrum five-byte integer form for 17030, matching the captured line 10 SAVE length.
CAPTURED_BASIC_INTEGER_PROGRAM_SAVE_LENGTH:
    DB $00,$00 ; 5D41: positive Spectrum integer
    DW 17030
    DB $00
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D46 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D56 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D66 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D76 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D86 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5D96 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DA6 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DB6 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DC6 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DD6 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DE6 ................
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5DF6 ..........

; IX-8: records a failed condition to select the not-yet response.
NOT_YET_FLAG:
    DB $00 ; 5E00 .

; IX-7: current condition/action parameter; shared bytecode workspace.
PARAMETER:
    DB $08 ; 5E01 .

; IX-6: set when a matching rule enters its action list.
COMMAND_MATCHED:
    DB $01 ; 5E02 .

; IX-5: condition/action handler index, used to select a pointer.
OPCODE_INDEX:
    DB $0C ; 5E03 .

; IX-4: first recognized command token, or $FF when the entire line is rejected.
VERB_TOKEN:
    DB $10 ; 5E04 .

; IX-3: second recognized command token, or $FF if no noun follows a recognized verb. A line rejected before verb recognition leaves this byte unchanged.
NOUN_TOKEN:
    DB $24 ; 5E05 $

; IX-2: reused by inventory, room item enumeration and dictionary matching.
SCRATCH_FLAG:
    DB $00 ; 5E06 .

; IX-1 after IX=$5E08; initialized to room 0.
CURRENT_ROOM:
    DB $00 ; 5E07 .

; Base of 30 bytes cleared by INIT. Byte 0 also selects the legacy darkness path in MAIN when nonzero. No decoded rule writes it.
GAME_VARIABLES:
    DB $00 ; 5E08 .

; IX+1: count of held items, excludes worn items; limit checked against six.
HELD_COUNT:
    DB $00,$00 ; 5E09 ..

; IX+$03: ENTER BOAT sets $FF at river cove. First YES moves to river bank with flag set; second YES clears it and removes boat object 6. Observed steps 46..48.
BOAT_JOURNEY_ACTIVE:
    DB $00 ; 5E0B .

; IX+4: incremented by ACT_TELL; reset on aircraft exit. Used for aircraft/fall/hazard deadlines and as an event flag. MCP observed 1,2,3,4 in aircraft, then 1 after exit.
TURN_EVENT_COUNTER:
    DB $00 ; 5E0C .

; IX+$05: DROP BRANCH at eroded bank sets $FF, consumes branch object 4 and creates bridge object 34. Observed step 56.
BRANCH_BRIDGE_BUILT:
    DB $00 ; 5E0D .

; IX+$06: PUSH BUTTON in the truck toggles the engine flag between $00 and $FF. Step 69 set it and the MCP alternate control test observed a second press clearing it. Successful PUSH PEDAL requires this flag and the joined-rope flag.
TRUCK_ENGINE_RUNNING:
    DB $00 ; 5E0E .

; IX+$07: PUSH PEDAL with engine running and joined rope sets $FF. DOWN then SOUTH subsequently enters rock tunnel. Observed steps 70..72.
TUNNEL_ROCK_CLEARED:
    DB $00 ; 5E0F .

; IX+$08: TO ROCK creates rock-attached rope object 22; subsequent TO TRUCK replaces it with joined rope object 37 and sets $FF. Observed steps 65 and 67.
ROCK_TRUCK_ROPE_CONNECTED:
    DB $00 ; 5E10 .

; IX+$09: INTO LIGHT sets $FF and creates armed light object 40, consuming explosive 9 and attachment 39. SWITCH SWITCH then clears flag and destroys armed light. Observed steps 82/84.
LANDING_LIGHT_EXPLOSIVE_ARMED:
    DB $00 ; 5E11 .

; IX+$0A: Detonating the armed light sets $FF and relocates tank object 17 from ravine room 36 to landing clearing 32. The tank is moved, not destroyed. Observed step 84.
TANK_DIVERTED_TO_LANDING:
    DB $00,$00 ; 5E12 ..

; IX+$0C: YES at safe prompt sets $FF before safe opens; flag stays set after 2709 and clears on leaving safe room for office. Not a safe-open flag. Observed steps 94..97.
SAFE_PROMPT_HANDLED:
    DB $00 ; 5E14 .

; IX+$0D: YES at safe prompt sets $FF; accepted 2709 clears it while creating open-safe object 32 and briefcase 23. Observed steps 94/95.
SAFE_COMBINATION_PENDING:
    DB $00 ; 5E15 .

; IX+$0E: Automatic office rule $7A98 sets $FF after printing surprise. The replay observed zero after entering and $FF after shooting. A separate MCP dispatcher trace confirmed the flag is still zero after the shooting list replaces object 26 with corpse 45, and $FF at the next prompt after the surprise list.
COLONEL_REACTION_SHOWN:
    DB $00 ; 5E16 .

; IX+$0F: written by the shadowed operator reaction at $7AB6. No decoded condition reads it.
FLIGHT_OPERATOR_SURPRISE_SHOWN:
    DB $00 ; 5E17 .

; IX+$10: used by the helicopter lever. Nonzero selects the ceiling crash. The escape and shooting lists can set it, but neither path is supported by ordinary decoded game state.
FLIGHT_OPERATOR_REMOVED:
    DB $00 ; 5E18 .

; IX+$11: WEAR JACKET sets $FF. The latch stays set after the ordinary drop in the helicopter and after the airborne jettison in room 48. The guard tests object 48's location. No decoded condition reads variable 17.
COLONEL_JACKET_WORN_LATCH:
    DB $00 ; 5E19 .

; IX+$12: latched $FF after successful WEAR PARACHUTE in room 0; selects safe lever-exit rule. Remains set after chute is consumed, so not a live worn-status flag. MCP verified.
PARACHUTE_EXIT_SAFE:
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 5E1A ............

; Four-character space-padded dictionary lookup buffer, $5E26..$5E29.
TOKEN_BUFFER:
    DB "LEVE" ; 5E26

; Two packed-BCD bytes, low pair first; zeroed at INIT; ADD/ADC with DAA in ACT_ADD_SCORE.
SCORE:
    DB $00 ; 5E2A .

; High decimal digit pair, printed before the low digit pair at SCORE.
SCORE_HIGH_BCD:
    DB $00 ; 5E2B .

; ------------------------------------------------------------------------
; INIT - Start a new game and initialize its working state.
;
; Clear variables and score, show instructions, copy 50-byte initial item
; list, set IX and starting room.
; ------------------------------------------------------------------------
INIT:
    LD HL,GAME_VARIABLES                   ; 5E2C: 21 08 5E
    LD B,$1E                               ; 5E2F: 06 1E

; Clear one of 30 game-variable bytes through HL; B counts down to zero before score reset and instructions.
INIT_CLEAR_VARIABLE_LOOP:
    LD (HL),$00                            ; 5E31: 36 00
    INC HL                                 ; 5E33: 23
    DJNZ INIT_CLEAR_VARIABLE_LOOP          ; 5E34: 10 FB
    LD HL,$0000                            ; 5E36: 21 00 00
    LD (SCORE),HL                          ; 5E39: 22 2A 5E
    CALL INSTRUCTIONS                      ; 5E3C: CD C5 9E
    LD HL,INITIAL_ITEM_ROOMS               ; 5E3F: 21 4A 75
    LD DE,ITEM_ROOMS                       ; 5E42: 11 7C 75
    LD BC,$0032                            ; 5E45: 01 32 00
    LDIR                                   ; 5E48: ED B0
    LD IX,GAME_VARIABLES                   ; 5E4A: DD 21 08 5E
    LD (IX-$01),$00                        ; 5E4E: DD 36 FF 00
    PUSH HL                                ; 5E52: E5
    JR RESTORE_GAME                        ; 5E53: 18 19

; Zero-terminated restore prompt, embedded between startup code blocks.
RESTORE_PROMPT:
    DB "WANT TO RESTORE A GAME?",$0D ; 5E55
    DB $00 ; 5E6D

; ------------------------------------------------------------------------
; RESTORE_GAME - Offer to restore a saved game before the first turn.
;
; Print restore prompt; read character; call $6626 for Y.
; ------------------------------------------------------------------------
RESTORE_GAME:
    LD HL,RESTORE_PROMPT                   ; 5E6E: 21 55 5E
    CALL PRINT_STRING                      ; 5E71: CD 26 69
    POP HL                                 ; 5E74: E1
    CALL GETCH                             ; 5E75: CD 98 68
    CP $59                                 ; 5E78: FE 59
    CALL Z,LOAD_GAME                       ; 5E7A: CC 26 66

; ------------------------------------------------------------------------
; MAIN - Begin a turn by displaying the player's surroundings.
;
; Main loop begins with screen reset. Corrects duplicate $5E6E label in
; original notes; instruction boundaries verified.
; ------------------------------------------------------------------------
MAIN:
    CALL CLEAR_SCREEN                      ; 5E7D: CD 07 69
    XOR A                                  ; 5E80: AF
    CP (IX+$00)                            ; 5E81: DD BE 00
    JR Z,DESCRIBE_ROOM                     ; 5E84: 28 4E
    CP (IX+$03)                            ; 5E86: DD BE 03
    JR Z,DARKNESS_CHECK_LIGHT_OBJECT       ; 5E89: 28 03
    DEC (IX+$03)                           ; 5E8B: DD 35 03

; With variable 0 nonzero, compare object 0's location with current room. Equality permits room description; otherwise select darkness text. Does not test whether object 0 is held.
DARKNESS_CHECK_LIGHT_OBJECT:
    LD A,(ITEM_ROOMS)                      ; 5E8E: 3A 7C 75
    CP (IX-$01)                            ; 5E91: DD BE FF
    JR Z,DESCRIBE_ROOM                     ; 5E94: 28 3E
    PUSH HL                                ; 5E96: E5
    JR DESCRIBE_DARKNESS                   ; 5E97: 18 20

; Zero-terminated text. LD HL at $5EB9, then CALL PRINT_STRING.
TEXT_DARKNESS:
    DB "EVERYTHING IS DARK.I CANT SEE.",$0D ; 5E99
    DB $00 ; 5EB8

; Print darkness message, restore saved HL, and decrement variable 4 if nonzero before automatic rules. ACT_TELL later increments the same counter.
DESCRIBE_DARKNESS:
    LD HL,TEXT_DARKNESS                    ; 5EB9: 21 99 5E
    CALL PRINT_STRING                      ; 5EBC: CD 26 69
    POP HL                                 ; 5EBF: E1
    XOR A                                  ; 5EC0: AF
    CP (IX+$04)                            ; 5EC1: DD BE 04
    JR Z,DARKNESS_RESUME_AUTO              ; 5EC4: 28 03
    DEC (IX+$04)                           ; 5EC6: DD 35 04

; Tail jump from the darkness path into PROCESS_AUTO_RULES; no independent subroutine return.
DARKNESS_RESUME_AUTO:
    JR PROCESS_AUTO_RULES                  ; 5EC9: 18 6F

; Zero-terminated text. LD HL at $5ED4, then CALL PRINT_STRING.
TEXT_ROOM_PREFIX:
    DB "I AM IN ",$00 ; 5ECB

; ------------------------------------------------------------------------
; DESCRIBE_ROOM - Describe the current room and list the objects visible
; there.
;
; Print current room through ROOM_POINTERS, then enumerate visible items.
; ------------------------------------------------------------------------
DESCRIBE_ROOM:
    LD HL,TEXT_ROOM_PREFIX                 ; 5ED4: 21 CB 5E
    CALL PRINT_STRING                      ; 5ED7: CD 26 69
    LD DE,ROOM_POINTERS                    ; 5EDA: 11 70 69
    LD L,(IX-$01)                          ; 5EDD: DD 6E FF
    LD H,$00                               ; 5EE0: 26 00
    ADD HL,HL                              ; 5EE2: 29
    ADD HL,DE                              ; 5EE3: 19
    LD E,(HL)                              ; 5EE4: 5E
    INC HL                                 ; 5EE5: 23
    LD D,(HL)                              ; 5EE6: 56
    EX DE,HL                               ; 5EE7: EB
    CALL PRINT_STRING                      ; 5EE8: CD 26 69
    LD (IX-$02),$00                        ; 5EEB: DD 36 FE 00
    LD HL,ITEM_ROOMS                       ; 5EEF: 21 7C 75
    LD C,$00                               ; 5EF2: 0E 00

; HL walks ITEM_ROOMS and C is object ID. Stop on $FF; print only objects whose location equals current room.
ROOM_SCAN_NEXT_ITEM:
    LD A,(HL)                              ; 5EF4: 7E
    CP $FF                                 ; 5EF5: FE FF
    JR Z,PROCESS_AUTO_RULES                ; 5EF7: 28 41
    CP (IX-$01)                            ; 5EF9: DD BE FF
    JR NZ,ROOM_ADVANCE_ITEM                ; 5EFC: 20 38
    XOR A                                  ; 5EFE: AF
    CP (IX-$02)                            ; 5EFF: DD BE FE
    JR NZ,ROOM_PRINT_ITEM_DESCRIPTION      ; 5F02: 20 1F
    PUSH HL                                ; 5F04: E5
    JR ROOM_PRINT_ITEMS_HEADING            ; 5F05: 18 12

; Zero-terminated text. LD HL at $5F19, then CALL PRINT_STRING.
TEXT_VISIBLE_ITEMS:
    DB "I CAN ALSO SEE :",$0D ; 5F07
    DB $00 ; 5F18

; Print visible-items heading once, restore item-list HL and mark IX-2 nonzero.
ROOM_PRINT_ITEMS_HEADING:
    LD HL,TEXT_VISIBLE_ITEMS               ; 5F19: 21 07 5F
    CALL PRINT_STRING                      ; 5F1C: CD 26 69
    POP HL                                 ; 5F1F: E1
    INC (IX-$02)                           ; 5F20: DD 34 FE

; Use C as object ID to fetch OBJECT_POINTERS[C], print its description and CR, preserving item-list HL.
ROOM_PRINT_ITEM_DESCRIPTION:
    PUSH HL                                ; 5F23: E5
    LD HL,OBJECT_POINTERS                  ; 5F24: 21 EE 71
    LD B,$00                               ; 5F27: 06 00
    ADD HL,BC                              ; 5F29: 09
    ADD HL,BC                              ; 5F2A: 09
    LD E,(HL)                              ; 5F2B: 5E
    INC HL                                 ; 5F2C: 23
    LD D,(HL)                              ; 5F2D: 56
    EX DE,HL                               ; 5F2E: EB
    CALL PRINT_STRING                      ; 5F2F: CD 26 69
    CALL PRINT_CR                          ; 5F32: CD FF 68
    POP HL                                 ; 5F35: E1

; Increment ITEM_ROOMS pointer and object index C, then resume room item scan.
ROOM_ADVANCE_ITEM:
    INC HL                                 ; 5F36: 23
    INC C                                  ; 5F37: 0C
    JR ROOM_SCAN_NEXT_ITEM                 ; 5F38: 18 BA

; ------------------------------------------------------------------------
; PROCESS_AUTO_RULES - Process automatic game events, hazards and story
; progression.
;
; Select automatic rule table at $7A0E and enter rule scanner.
; ------------------------------------------------------------------------
PROCESS_AUTO_RULES:
    LD HL,AUTO_RULES                       ; 5F3A: 21 0E 7A
    JP SCAN_RULE                           ; 5F3D: C3 F9 5F

; ------------------------------------------------------------------------
; ACT_TELL - Advance the turn/event counter and request the next command.
;
; Unwind action context; increment TURN_EVENT_COUNTER (IX+4), then enter
; PROMPT_COMMAND. Counter changes corroborated by MCP keyboard play.
; ------------------------------------------------------------------------
ACT_TELL:
    POP BC                                 ; 5F40: C1
    POP HL                                 ; 5F41: E1
    INC (IX+$04)                           ; 5F42: DD 34 04
    JR PROMPT_COMMAND                      ; 5F45: 18 15

; Zero-terminated text. LD HL at $5F5C, then CALL PRINT_STRING.
TEXT_COMMAND_PROMPT:
    DB "TELL ME WHAT TO DO ",$0D ; 5F47
    DB $00 ; 5F5B

; ------------------------------------------------------------------------
; PROMPT_COMMAND - Ask what to do and read the player's command.
;
; Print command prompt, read line, clear not-yet flag and look up first
; token.
; ------------------------------------------------------------------------
PROMPT_COMMAND:
    LD HL,TEXT_COMMAND_PROMPT              ; 5F5C: 21 47 5F
    CALL PRINT_STRING                      ; 5F5F: CD 26 69
    CALL GET_COMMAND_LINE                  ; 5F62: CD 92 61
    LD (IX-$08),$00                        ; 5F65: DD 36 F8 00

; Store each lookup result until one succeeds. The first recognized dictionary token becomes the verb, regardless of its grammatical role.
PARSE_NEXT_VERB_WORD:
    CALL GET_TOKEN                         ; 5F69: CD D4 65
    LD (VERB_TOKEN),A                      ; 5F6C: 32 04 5E
    CP $FF                                 ; 5F6F: FE FF
    JR NZ,PARSE_INITIALIZE_NOUN            ; 5F71: 20 33
    LD A,(HL)                              ; 5F73: 7E
    CP $00                                 ; 5F74: FE 00
    JR NZ,PARSE_SKIP_UNKNOWN_VERB          ; 5F76: 20 1F

; No verb was recognized. VERB_TOKEN is $FF and NOUN_TOKEN retains its earlier value. Save input HL and jump over the response text to its printer.
PARSE_REJECT_COMMAND:
    PUSH HL                                ; 5F78: E5
    JR PARSE_PRINT_NOT_UNDERSTOOD          ; 5F79: 18 13

; Zero-terminated text. LD HL at $5F8E, then CALL PRINT_STRING.
TEXT_NOT_UNDERSTOOD:
    DB "I DONT UNDERSTAND",$0D ; 5F7B
    DB $00 ; 5F8D

; Print unknown-command response, restore saved HL and resume automatic rules rather than retrying within this block.
PARSE_PRINT_NOT_UNDERSTOOD:
    LD HL,TEXT_NOT_UNDERSTOOD              ; 5F8E: 21 7B 5F
    CALL PRINT_STRING                      ; 5F91: CD 26 69
    POP HL                                 ; 5F94: E1
    JR PROCESS_AUTO_RULES                  ; 5F95: 18 A3

; Scan unknown word to space or zero. Space advances to another verb lookup; zero rejects the command.
PARSE_SKIP_UNKNOWN_VERB:
    LD A,(HL)                              ; 5F97: 7E
    CP $20                                 ; 5F98: FE 20
    JR NZ,PARSE_ADVANCE_UNKNOWN_VERB_CHAR  ; 5F9A: 20 03
    INC HL                                 ; 5F9C: 23
    JR PARSE_NEXT_VERB_WORD                ; 5F9D: 18 CA

; Reject on input terminator; otherwise advance HL one character and continue skipping the unknown word.
PARSE_ADVANCE_UNKNOWN_VERB_CHAR:
    CP $00                                 ; 5F9F: FE 00
    JR Z,PARSE_REJECT_COMMAND              ; 5FA1: 28 D5
    INC HL                                 ; 5FA3: 23
    JR PARSE_SKIP_UNKNOWN_VERB             ; 5FA4: 18 F1

; Set NOUN_TOKEN=$FF before scanning past the recognized verb's remaining characters.
PARSE_INITIALIZE_NOUN:
    LD (IX-$03),$FF                        ; 5FA6: DD 36 FD FF

; Advance to the verb's next space, including characters beyond its four-letter lookup prefix; end-of-line proceeds to direction handling.
PARSE_SKIP_VERB_REMAINDER:
    LD A,(HL)                              ; 5FAA: 7E
    CP $20                                 ; 5FAB: FE 20
    JR Z,PARSE_NEXT_NOUN_WORD              ; 5FAD: 28 08
    CP $00                                 ; 5FAF: FE 00
    JP Z,TRY_DIRECTION                     ; 5FB1: CA CE 5F
    INC HL                                 ; 5FB4: 23
    JR PARSE_SKIP_VERB_REMAINDER           ; 5FB5: 18 F3

; Skip one space and look up the next word in the same dictionary. The first recognized token after the verb becomes NOUN_TOKEN. A match goes straight to direction handling, ignoring any remaining words.
PARSE_NEXT_NOUN_WORD:
    INC HL                                 ; 5FB7: 23
    CALL GET_TOKEN                         ; 5FB8: CD D4 65
    LD (NOUN_TOKEN),A                      ; 5FBB: 32 05 5E
    CP $FF                                 ; 5FBE: FE FF
    JR NZ,TRY_DIRECTION                    ; 5FC0: 20 0C

; Walk unknown noun characters to space or zero; try another noun word at space, otherwise continue with noun $FF.
PARSE_SKIP_UNKNOWN_NOUN:
    LD A,(HL)                              ; 5FC2: 7E
    CP $00                                 ; 5FC3: FE 00
    JR Z,TRY_DIRECTION                     ; 5FC5: 28 07
    CP $20                                 ; 5FC7: FE 20
    JR Z,PARSE_NEXT_NOUN_WORD              ; 5FC9: 28 EC
    INC HL                                 ; 5FCB: 23
    JR PARSE_SKIP_UNKNOWN_NOUN             ; 5FCC: 18 F4

; ------------------------------------------------------------------------
; TRY_DIRECTION - Try to move the player in the requested direction.
;
; Select current room movement list; match first token to direction and
; set destination.
; ------------------------------------------------------------------------
TRY_DIRECTION:
    LD D,$00                               ; 5FCE: 16 00
    LD E,(IX-$01)                          ; 5FD0: DD 5E FF
    LD HL,MOVEMENT_POINTERS                ; 5FD3: 21 AE 75
    ADD HL,DE                              ; 5FD6: 19
    ADD HL,DE                              ; 5FD7: 19
    LD E,(HL)                              ; 5FD8: 5E
    INC HL                                 ; 5FD9: 23
    LD D,(HL)                              ; 5FDA: 56
    EX DE,HL                               ; 5FDB: EB

; Test direction-token/destination pairs. Matching VERB_TOKEN loads the following destination into CURRENT_ROOM and jumps to MAIN; $FF falls back to command rules.
DIRECTION_SCAN_EXIT:
    LD A,(HL)                              ; 5FDC: 7E
    CP $FF                                 ; 5FDD: FE FF
    JR Z,PROCESS_COMMAND_RULES             ; 5FDF: 28 11
    CP (IX-$04)                            ; 5FE1: DD BE FC
    JR NZ,DIRECTION_ADVANCE_EXIT           ; 5FE4: 20 08
    INC HL                                 ; 5FE6: 23
    LD A,(HL)                              ; 5FE7: 7E
    LD (IX-$01),A                          ; 5FE8: DD 77 FF
    JP MAIN                                ; 5FEB: C3 7D 5E

; Skip the unmatched direction token and its destination byte, then inspect the next pair.
DIRECTION_ADVANCE_EXIT:
    INC HL                                 ; 5FEE: 23
    INC HL                                 ; 5FEF: 23
    JR DIRECTION_SCAN_EXIT                 ; 5FF0: 18 EA

; ------------------------------------------------------------------------
; PROCESS_COMMAND_RULES - Find the game rule that handles the player's
; command.
;
; Select verb/noun rules at $8DC4 and clear command-match flag.
; ------------------------------------------------------------------------
PROCESS_COMMAND_RULES:
    LD HL,COMMAND_RULES                    ; 5FF2: 21 C4 8D
    LD (IX-$06),$00                        ; 5FF5: DD 36 FA 00

; ------------------------------------------------------------------------
; SCAN_RULE - Scan verb/noun rules and choose the appropriate response.
;
; Six-byte rule records: verb, noun, condition pointer, action pointer.
; Zero verb ends table; $FF is wildcard.
; ------------------------------------------------------------------------
SCAN_RULE:
    LD A,(HL)                              ; 5FF9: 7E
    OR A                                   ; 5FFA: B7
    JR NZ,RULE_MATCH_VERB                  ; 5FFB: 20 74
    CP (IX-$06)                            ; 5FFD: DD BE FA
    JP NZ,PROCESS_AUTO_RULES               ; 6000: C2 3A 5F
    LD A,(IX-$04)                          ; 6003: DD 7E FC
    CP $0D                                 ; 6006: FE 0D
    JR C,RULE_REJECT_DIRECTION             ; 6008: 38 3C
    LD A,(IX-$08)                          ; 600A: DD 7E F8
    OR A                                   ; 600D: B7
    JR NZ,RULE_REJECT_NOT_YET              ; 600E: 20 15
    PUSH HL                                ; 6010: E5
    JR RULE_PRINT_CANNOT                   ; 6011: 18 08

; Zero-terminated text. LD HL at $601B, then CALL PRINT_STRING.
TEXT_CANNOT:
    DB "I CANT",$0D ; 6013
    DB $00 ; 601A

; Print generic cannot response after rule-table exhaustion, pop saved HL and resume automatic rules.
RULE_PRINT_CANNOT:
    LD HL,TEXT_CANNOT                      ; 601B: 21 13 60
    CALL PRINT_STRING                      ; 601E: CD 26 69
    POP HL                                 ; 6021: E1
    JP PROCESS_AUTO_RULES                  ; 6022: C3 3A 5F

; Save HL and branch over embedded text when no command action ran but at least one condition failed.
RULE_REJECT_NOT_YET:
    PUSH HL                                ; 6025: E5
    JR RULE_PRINT_NOT_YET                  ; 6026: 18 14

; Zero-terminated text. LD HL at $603C, then CALL PRINT_STRING.
TEXT_CANNOT_YET:
    DB "I CANT DO THAT YET",$0D ; 6028
    DB $00 ; 603B

; Print conditional not-yet response, restore saved HL and resume automatic rules.
RULE_PRINT_NOT_YET:
    LD HL,TEXT_CANNOT_YET                  ; 603C: 21 28 60
    CALL PRINT_STRING                      ; 603F: CD 26 69
    POP HL                                 ; 6042: E1
    JP PROCESS_AUTO_RULES                  ; 6043: C3 3A 5F

; Save HL and select the no-direction response when unmatched VERB_TOKEN is below $0D.
RULE_REJECT_DIRECTION:
    PUSH HL                                ; 6046: E5
    JR RULE_PRINT_CANNOT_GO                ; 6047: 18 1D

; Zero-terminated text. LD HL at $6066, then CALL PRINT_STRING.
TEXT_CANNOT_GO:
    DB "I CANT GO IN THAT DIRECTION",$0D ; 6049
    DB $00 ; 6065

; Print no-direction response, restore saved HL and resume automatic rules.
RULE_PRINT_CANNOT_GO:
    LD HL,TEXT_CANNOT_GO                   ; 6066: 21 49 60
    CALL PRINT_STRING                      ; 6069: CD 26 69
    POP HL                                 ; 606C: E1
    JP PROCESS_AUTO_RULES                  ; 606D: C3 3A 5F
    DB $00 ; 6070 .

; A holds the rule's verb byte. Accept $FF wildcard or current VERB_TOKEN; otherwise advance six bytes.
RULE_MATCH_VERB:
    CP $FF                                 ; 6071: FE FF
    JR Z,RULE_MATCH_NOUN                   ; 6073: 28 0C
    CP (IX-$04)                            ; 6075: DD BE FC
    JR Z,RULE_MATCH_NOUN                   ; 6078: 28 07

; HL points at a rule's verb byte; add six to reach the next complete rule record and restart SCAN_RULE.
RULE_ADVANCE_RECORD:
    LD DE,$0006                            ; 607A: 11 06 00
    ADD HL,DE                              ; 607D: 19
    JP SCAN_RULE                           ; 607E: C3 F9 5F

; Advance from verb to noun byte; accept $FF wildcard or NOUN_TOKEN. On mismatch back up HL before skipping the six-byte record.
RULE_MATCH_NOUN:
    INC HL                                 ; 6081: 23
    LD A,(HL)                              ; 6082: 7E
    CP $FF                                 ; 6083: FE FF
    JR Z,RULE_LOAD_CONDITIONS              ; 6085: 28 08
    CP (IX-$03)                            ; 6087: DD BE FD
    JR Z,RULE_LOAD_CONDITIONS              ; 608A: 28 03
    DEC HL                                 ; 608C: 2B
    JR RULE_ADVANCE_RECORD                 ; 608D: 18 EB

; Read little-endian condition-list pointer into BC; leave HL on action-pointer low byte for the condition/action dispatch transition.
RULE_LOAD_CONDITIONS:
    INC HL                                 ; 608F: 23
    LD C,(HL)                              ; 6090: 4E
    INC HL                                 ; 6091: 23
    LD B,(HL)                              ; 6092: 46
    INC HL                                 ; 6093: 23

; ------------------------------------------------------------------------
; NEXT_CONDITION - Read and execute the next test in a rule's condition
; list.
;
; Condition opcode $FF enters actions; otherwise read parameter and
; indirect-jump via CONDITION_HANDLERS.
; ------------------------------------------------------------------------
NEXT_CONDITION:
    LD A,(BC)                              ; 6094: 0A
    CP $FF                                 ; 6095: FE FF
    JP Z,ENTER_ACTION_LIST                 ; 6097: CA 60 61
    LD (OPCODE_INDEX),A                    ; 609A: 32 03 5E
    INC BC                                 ; 609D: 03
    LD A,(BC)                              ; 609E: 0A
    LD (PARAMETER),A                       ; 609F: 32 01 5E
    PUSH HL                                ; 60A2: E5
    LD HL,CONDITION_HANDLERS               ; 60A3: 21 4E 61
    LD D,$00                               ; 60A6: 16 00
    LD E,(IX-$05)                          ; 60A8: DD 5E FB
    ADD HL,DE                              ; 60AB: 19
    ADD HL,DE                              ; 60AC: 19
    LD E,(HL)                              ; 60AD: 5E
    INC HL                                 ; 60AE: 23
    LD D,(HL)                              ; 60AF: 56
    EX DE,HL                               ; 60B0: EB
    JP (HL)                                ; 60B1: E9

; ------------------------------------------------------------------------
; CHK_ROOM - Test whether the player is in the required room.
;
; Dispatch $00: Compare parameter with current room.
; ------------------------------------------------------------------------
CHK_ROOM:
    LD A,(PARAMETER)                       ; 60B2: 3A 01 5E
    CP (IX-$01)                            ; 60B5: DD BE FF
    JR Z,CONDITION_PASSED                  ; 60B8: 28 5A

; ------------------------------------------------------------------------
; CONDITION_FAILED - Reject this rule and try the next one.
;
; Restore rule pointer, skip action pointer, set not-yet flag and scan
; following rule.
; ------------------------------------------------------------------------
CONDITION_FAILED:
    POP HL                                 ; 60BA: E1
    INC HL                                 ; 60BB: 23
    INC HL                                 ; 60BC: 23
    LD (IX-$08),$01                        ; 60BD: DD 36 F8 01
    JP SCAN_RULE                           ; 60C1: C3 F9 5F

; ------------------------------------------------------------------------
; CHK_HERE - Test whether an object is accessible in the room or
; inventory.
;
; Dispatch $01: Accept item in current room, worn, or held.
; ------------------------------------------------------------------------
CHK_HERE:
    LD HL,ITEM_ROOMS                       ; 60C4: 21 7C 75
    LD D,$00                               ; 60C7: 16 00
    LD E,(IX-$07)                          ; 60C9: DD 5E F9
    ADD HL,DE                              ; 60CC: 19
    LD A,(HL)                              ; 60CD: 7E
    CP (IX-$01)                            ; 60CE: DD BE FF
    JR Z,CONDITION_PASSED                  ; 60D1: 28 41
    CP $FD                                 ; 60D3: FE FD
    JR NC,CONDITION_PASSED                 ; 60D5: 30 3D
    JR CONDITION_FAILED                    ; 60D7: 18 E1

; ------------------------------------------------------------------------
; CHK_REFRESH_BELOW_THRESHOLD - Compare the full Z80 refresh register byte
; with a threshold.
; Input: PARAMETER is the unsigned threshold.
; Result: Continue the condition list only if the sampled R value is
; strictly lower.
; Notes: Retained as dispatch slot $02, with zero referenced condition
; sites.
;
; Dispatch $02: Read the full Z80 R byte and accept if it is strictly
; below the threshold. No referenced rule uses this opcode.
; ------------------------------------------------------------------------
CHK_REFRESH_BELOW_THRESHOLD:
    LD A,R                                 ; 60D9: ED 5F
    SUB (IX-$07)                           ; 60DB: DD 96 F9
    JR C,CONDITION_PASSED                  ; 60DE: 38 34
    JR CONDITION_FAILED                    ; 60E0: 18 D8

; ------------------------------------------------------------------------
; CHK_AWAY - Test whether an object is absent from the room and inventory.
;
; Dispatch $03: Accept item absent from room and neither worn nor held.
; ------------------------------------------------------------------------
CHK_AWAY:
    LD HL,ITEM_ROOMS                       ; 60E2: 21 7C 75
    LD D,$00                               ; 60E5: 16 00
    LD E,(IX-$07)                          ; 60E7: DD 5E F9
    ADD HL,DE                              ; 60EA: 19
    LD A,(HL)                              ; 60EB: 7E
    CP (IX-$01)                            ; 60EC: DD BE FF
    JR Z,CONDITION_FAILED                  ; 60EF: 28 C9
    CP $FD                                 ; 60F1: FE FD
    JR NC,CONDITION_FAILED                 ; 60F3: 30 C5
    JR CONDITION_PASSED                    ; 60F5: 18 1D

; ------------------------------------------------------------------------
; CHK_WORN - Test whether the player is wearing an object.
;
; Dispatch $04: Accept item location $FD.
; ------------------------------------------------------------------------
CHK_WORN:
    LD HL,ITEM_ROOMS                       ; 60F7: 21 7C 75
    LD D,$00                               ; 60FA: 16 00
    LD E,(IX-$07)                          ; 60FC: DD 5E F9
    ADD HL,DE                              ; 60FF: 19
    LD A,(HL)                              ; 6100: 7E
    CP $FD                                 ; 6101: FE FD
    JR Z,CONDITION_PASSED                  ; 6103: 28 0F
    JR CONDITION_FAILED                    ; 6105: 18 B3

; ------------------------------------------------------------------------
; CHK_FLAG_SET - Test whether a game flag or variable is nonzero.
;
; Dispatch $05: Accept nonzero game variable selected by parameter.
; ------------------------------------------------------------------------
CHK_FLAG_SET:
    LD HL,GAME_VARIABLES                   ; 6107: 21 08 5E
    LD D,$00                               ; 610A: 16 00
    LD E,(IX-$07)                          ; 610C: DD 5E F9
    ADD HL,DE                              ; 610F: 19
    LD A,(HL)                              ; 6110: 7E
    OR A                                   ; 6111: B7
    JR Z,CONDITION_FAILED                  ; 6112: 28 A6

; ------------------------------------------------------------------------
; CONDITION_PASSED - Accept this test and continue checking the rule.
;
; Restore rule pointer, advance condition bytecode and test next opcode.
; ------------------------------------------------------------------------
CONDITION_PASSED:
    POP HL                                 ; 6114: E1
    INC BC                                 ; 6115: 03
    JP NEXT_CONDITION                      ; 6116: C3 94 60

; ------------------------------------------------------------------------
; CHK_VARIABLE - Test whether a game variable has the required value.
;
; Dispatch $06: Consume extra condition byte and compare with selected
; variable.
; ------------------------------------------------------------------------
CHK_VARIABLE:
    INC BC                                 ; 6119: 03
    LD A,(BC)                              ; 611A: 0A
    LD HL,GAME_VARIABLES                   ; 611B: 21 08 5E
    LD D,$00                               ; 611E: 16 00
    LD E,(IX-$07)                          ; 6120: DD 5E F9
    ADD HL,DE                              ; 6123: 19
    CP (HL)                                ; 6124: BE
    JR NZ,CONDITION_FAILED                 ; 6125: 20 93
    JR CONDITION_PASSED                    ; 6127: 18 EB

; ------------------------------------------------------------------------
; CHK_FLAG_CLEAR - Test whether a game flag or variable is zero.
;
; Dispatch $07: Accept zero game variable selected by parameter.
; ------------------------------------------------------------------------
CHK_FLAG_CLEAR:
    LD HL,GAME_VARIABLES                   ; 6129: 21 08 5E
    LD D,$00                               ; 612C: 16 00
    LD E,(IX-$07)                          ; 612E: DD 5E F9
    ADD HL,DE                              ; 6131: 19
    LD A,(HL)                              ; 6132: 7E
    OR A                                   ; 6133: B7
    JP NZ,CONDITION_FAILED                 ; 6134: C2 BA 60
    JR CONDITION_PASSED                    ; 6137: 18 DB

; ------------------------------------------------------------------------
; CHK_HELD - Test whether the player carries or wears an object.
;
; Dispatch $08: Accept item location $FE or $FD (held or worn).
; ------------------------------------------------------------------------
CHK_HELD:
    LD HL,ITEM_ROOMS                       ; 6139: 21 7C 75
    LD D,$00                               ; 613C: 16 00
    LD E,(IX-$07)                          ; 613E: DD 5E F9
    ADD HL,DE                              ; 6141: 19
    LD A,(HL)                              ; 6142: 7E
    CP $FE                                 ; 6143: FE FE
    JR Z,CONDITION_PASSED                  ; 6145: 28 CD
    CP $FD                                 ; 6147: FE FD
    JR Z,CONDITION_PASSED                  ; 6149: 28 C9
    JP CONDITION_FAILED                    ; 614B: C3 BA 60

; Little-endian handler pointers; selected by doubled bytecode index at $60A3.
CONDITION_HANDLERS:
    DW CHK_ROOM                         ; 614E: index $00 - 120 referenced bytecode sites
    DW CHK_HERE                         ; 6150: index $01 - 35 referenced bytecode sites
    DW CHK_REFRESH_BELOW_THRESHOLD      ; 6152: index $02 - 0 referenced bytecode sites
    DW CHK_AWAY                         ; 6154: index $03 - 4 referenced bytecode sites
    DW CHK_WORN                         ; 6156: index $04 - 3 referenced bytecode sites
    DW CHK_FLAG_SET                     ; 6158: index $05 - 21 referenced bytecode sites
    DW CHK_VARIABLE                     ; 615A: index $06 - 8 referenced bytecode sites
    DW CHK_FLAG_CLEAR                   ; 615C: index $07 - 14 referenced bytecode sites
    DW CHK_HELD                         ; 615E: index $08 - 6 referenced bytecode sites

; ------------------------------------------------------------------------
; ENTER_ACTION_LIST - Begin the actions for a rule whose conditions
; passed.
;
; Load action-list pointer from rule, set match flag and begin action
; dispatch.
; ------------------------------------------------------------------------
ENTER_ACTION_LIST:
    LD C,(HL)                              ; 6160: 4E
    INC HL                                 ; 6161: 23
    LD B,(HL)                              ; 6162: 46
    INC HL                                 ; 6163: 23
    LD (IX-$06),$01                        ; 6164: DD 36 FA 01

; ------------------------------------------------------------------------
; NEXT_ACTION - Read and execute the next action in the current rule.
; Input: BC points to the next action opcode. HL points to the next rule
; record.
; Notes: For $FF, jump straight to SCAN_RULE with HL unchanged. Otherwise
; save HL, then BC after advancing it past the opcode, and jump through
; the dispatch table.
;
; Action opcode $FF resumes rule scan; otherwise read parameter, save
; context, indirect-jump via ACTION_HANDLERS.
; ------------------------------------------------------------------------
NEXT_ACTION:
    LD A,(BC)                              ; 6168: 0A
    CP $FF                                 ; 6169: FE FF
    JP Z,SCAN_RULE                         ; 616B: CA F9 5F
    LD (OPCODE_INDEX),A                    ; 616E: 32 03 5E
    INC BC                                 ; 6171: 03
    LD A,(BC)                              ; 6172: 0A
    LD (PARAMETER),A                       ; 6173: 32 01 5E
    PUSH HL                                ; 6176: E5
    PUSH BC                                ; 6177: C5
    LD HL,ACTION_HANDLERS                  ; 6178: 21 B9 61
    LD D,$00                               ; 617B: 16 00
    LD E,(IX-$05)                          ; 617D: DD 5E FB
    ADD HL,DE                              ; 6180: 19
    ADD HL,DE                              ; 6181: 19
    LD E,(HL)                              ; 6182: 5E
    INC HL                                 ; 6183: 23
    LD D,(HL)                              ; 6184: 56
    EX DE,HL                               ; 6185: EB
    JP (HL)                                ; 6186: E9

; ------------------------------------------------------------------------
; GET_ITEM_LOCATION - Look up where an object is currently located.
; Input: PARAMETER is the object ID.
; Result: A is the location code; HL points to its byte in ITEM_ROOMS.
;
; Return A=location and HL=address of item selected by parameter.
; ------------------------------------------------------------------------
GET_ITEM_LOCATION:
    LD HL,ITEM_ROOMS                       ; 6187: 21 7C 75
    LD B,$00                               ; 618A: 06 00
    LD C,(IX-$07)                          ; 618C: DD 4E F9
    ADD HL,BC                              ; 618F: 09
    LD A,(HL)                              ; 6190: 7E
    RET                                    ; 6191: C9

; ------------------------------------------------------------------------
; GET_COMMAND_LINE - Read a command into the game's command buffer.
; Result: COMMAND_BUFFER contains zero-terminated input; HL points to its
; start.
;
; Set HL to 33-byte command buffer and tail-call READ_LINE.
; ------------------------------------------------------------------------
GET_COMMAND_LINE:
    LD HL,COMMAND_BUFFER                   ; 6192: 21 98 61
    JP READ_LINE                           ; 6195: C3 C9 68

; 33 bytes through $61B8; mutable captured input, not instructions.
COMMAND_BUFFER:
    DB "PULL LEVER",$00 ; 6198
    DB $00,$00 ; 61A3 ..

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven.
CAPTURED_OLD_COMMAND_FRAGMENT:
    DB "A SMALL HOLE IN PANE" ; 61A5

; Little-endian handler pointers; selected by doubled bytecode index at $6178.
ACTION_HANDLERS:
    DW ACT_INVENTORY                    ; 61B9: index $00 - 1 referenced bytecode sites
    DW ACT_REMOVE                       ; 61BB: index $01 - 0 referenced bytecode sites
    DW ACT_GET                          ; 61BD: index $02 - 12 referenced bytecode sites
    DW ACT_DROP                         ; 61BF: index $03 - 23 referenced bytecode sites
    DW ACT_WEAR                         ; 61C1: index $04 - 3 referenced bytecode sites
    DW ACT_MESSAGE                      ; 61C3: index $05 - 111 referenced bytecode sites
    DW ACT_REDESCRIBE                   ; 61C5: index $06 - 12 referenced bytecode sites
    DW ACT_AUTO                         ; 61C7: index $07 - 61 referenced bytecode sites
    DW ACT_GOTO                         ; 61C9: index $08 - 12 referenced bytecode sites
    DW ACT_SET_FLAG                     ; 61CB: index $09 - 21 referenced bytecode sites
    DW ACT_CLEAR_FLAG                   ; 61CD: index $0A - 11 referenced bytecode sites
    DW ACT_SWAP                         ; 61CF: index $0B - 2 referenced bytecode sites
    DW ACT_END_GAME                     ; 61D1: index $0C - 22 referenced bytecode sites
    DW ACT_OK                           ; 61D3: index $0D - 34 referenced bytecode sites
    DW ACT_QUIT                         ; 61D5: index $0E - 1 referenced bytecode sites
    DW ACT_SET_VARIABLE                 ; 61D7: index $0F - 0 referenced bytecode sites
    DW ACT_CREATE                       ; 61D9: index $10 - 31 referenced bytecode sites
    DW ACT_DESTROY                      ; 61DB: index $11 - 35 referenced bytecode sites
    DW ACT_ADD_SCORE                    ; 61DD: index $12 - 0 referenced bytecode sites
    DW ACT_SCORE                        ; 61DF: index $13 - 0 referenced bytecode sites
    DW ACT_RESTART_AUTO_RULES           ; 61E1: index $14 - 0 referenced bytecode sites
    DW ACT_TELL                         ; 61E3: index $15 - 22 referenced bytecode sites
    DW ACT_RESTART_AUTO_RULES           ; 61E5: index $16 - 0 referenced bytecode sites
    DW ACT_RESTART_AUTO_RULES           ; 61E7: index $17 - 0 referenced bytecode sites
    DW ACT_RESTART_AUTO_RULES           ; 61E9: index $18 - 0 referenced bytecode sites

; ------------------------------------------------------------------------
; ACT_INVENTORY - Show the objects the player carries or wears.
; Notes: Worn items receive a suffix; an empty inventory prints NOTHING AT
; ALL.
;
; Dispatch $00: Print carried/worn objects, mark worn entries, or print
; NOTHING AT ALL when empty.
; ------------------------------------------------------------------------
ACT_INVENTORY:
    PUSH HL                                ; 61EB: E5
    JR INVENTORY_PRINT_HEADING             ; 61EC: 18 1F

; Zero-terminated text. LD HL at $620D, then CALL PRINT_STRING.
TEXT_INVENTORY_HEADING:
    DB "I HAVE WITH ME THE FOLLOWING:",$0D ; 61EE
    DB $00 ; 620C

; Print inventory heading, restore saved context, clear found-item flag IX-2 and initialize ITEM_ROOMS scan with C=0.
INVENTORY_PRINT_HEADING:
    LD HL,TEXT_INVENTORY_HEADING           ; 620D: 21 EE 61
    CALL PRINT_STRING                      ; 6210: CD 26 69
    POP HL                                 ; 6213: E1
    LD (IX-$02),$00                        ; 6214: DD 36 FE 00
    LD HL,ITEM_ROOMS                       ; 6218: 21 7C 75
    LD C,$00                               ; 621B: 0E 00

; Stop at $FF. Ignore locations below $FD; print held/worn descriptions and append worn suffix for location $FD.
INVENTORY_SCAN_ITEM:
    LD A,(HL)                              ; 621D: 7E
    CP $FF                                 ; 621E: FE FF
    JR Z,INVENTORY_FINISH                  ; 6220: 28 42
    CP $FD                                 ; 6222: FE FD
    JR C,INVENTORY_ADVANCE_ITEM            ; 6224: 38 3A
    LD (IX-$02),$01                        ; 6226: DD 36 FE 01
    PUSH HL                                ; 622A: E5
    LD HL,OBJECT_POINTERS                  ; 622B: 21 EE 71
    LD B,$00                               ; 622E: 06 00
    ADD HL,BC                              ; 6230: 09
    ADD HL,BC                              ; 6231: 09
    LD E,(HL)                              ; 6232: 5E
    INC HL                                 ; 6233: 23
    LD D,(HL)                              ; 6234: 56
    EX DE,HL                               ; 6235: EB
    CALL PRINT_STRING                      ; 6236: CD 26 69
    POP HL                                 ; 6239: E1
    LD A,(HL)                              ; 623A: 7E
    CP $FD                                 ; 623B: FE FD
    JR NZ,INVENTORY_END_ITEM_LINE          ; 623D: 20 1E
    PUSH HL                                ; 623F: E5
    LD HL,TEXT_WORN_SUFFIX                 ; 6240: 21 49 62
    CALL PRINT_STRING                      ; 6243: CD 26 69
    POP HL                                 ; 6246: E1
    JR INVENTORY_END_ITEM_LINE             ; 6247: 18 14

; Zero-terminated text. LD HL at $6240, then CALL PRINT_STRING.
TEXT_WORN_SUFFIX:
    DB " WHICH I AM WEARING",$00 ; 6249

; Emit CR after one listed item, then fall through to advance the inventory scan.
INVENTORY_END_ITEM_LINE:
    CALL PRINT_CR                          ; 625D: CD FF 68

; Increment item-list pointer HL and object index C; loop to INVENTORY_SCAN_ITEM.
INVENTORY_ADVANCE_ITEM:
    INC HL                                 ; 6260: 23
    INC C                                  ; 6261: 0C
    JR INVENTORY_SCAN_ITEM                 ; 6262: 18 B9

; At sentinel, restart automatic rules if an item was shown. For an empty inventory, save HL and print the empty-inventory response first.
INVENTORY_FINISH:
    XOR A                                  ; 6264: AF
    CP (IX-$02)                            ; 6265: DD BE FE
    JP NZ,ACT_RESTART_AUTO_RULES           ; 6268: C2 75 65
    PUSH HL                                ; 626B: E5
    JR INVENTORY_PRINT_EMPTY               ; 626C: 18 10

; Zero-terminated text. LD HL at $627E, then CALL PRINT_STRING.
TEXT_INVENTORY_EMPTY:
    DB "NOTHING AT ALL",$0D ; 626E
    DB $00 ; 627D

; Print nothing-at-all response, restore saved HL, then leave the action list through ACT_RESTART_AUTO_RULES.
INVENTORY_PRINT_EMPTY:
    LD HL,TEXT_INVENTORY_EMPTY             ; 627E: 21 6E 62
    CALL PRINT_STRING                      ; 6281: CD 26 69
    POP HL                                 ; 6284: E1
    JP ACT_RESTART_AUTO_RULES              ; 6285: C3 75 65

; ------------------------------------------------------------------------
; ACT_REMOVE - Take off a worn item and move it into the held inventory.
; Input: PARAMETER is the object ID.
; Notes: Checks worn status first, then rejects HELD_COUNT exactly equal
; to MAX_HELD_ITEMS. The jacket-specific rule uses ACT_DROP.
;
; Dispatch $01: Move worn item to held; enforce six-held-item limit.
; ------------------------------------------------------------------------
ACT_REMOVE:
    CALL GET_ITEM_LOCATION                 ; 6288: CD 87 61
    CP $FD                                 ; 628B: FE FD
    JR Z,REMOVE_CHECK_CAPACITY             ; 628D: 28 22
    PUSH HL                                ; 628F: E5
    JR REMOVE_PRINT_NOT_WORN               ; 6290: 18 15

; Zero-terminated text. LD HL at $62A7, then CALL PRINT_STRING.
TEXT_NOT_WEARING:
    DB "I AM NOT WEARING IT",$0D ; 6292
    DB $00 ; 62A6

; Report item is not worn, restore saved HL and abandon the action list.
REMOVE_PRINT_NOT_WORN:
    LD HL,TEXT_NOT_WEARING                 ; 62A7: 21 92 62
    CALL PRINT_STRING                      ; 62AA: CD 26 69
    POP HL                                 ; 62AD: E1
    JP ACT_RESTART_AUTO_RULES              ; 62AE: C3 75 65

; Selected item is worn. If HELD_COUNT is exactly six, print hands-full response; otherwise convert it to held.
REMOVE_CHECK_CAPACITY:
    LD A,(IX+$01)                          ; 62B1: DD 7E 01
    CP MAX_HELD_ITEMS                      ; 62B4: FE 06
    JR NZ,REMOVE_MARK_HELD                 ; 62B6: 20 28
    PUSH HL                                ; 62B8: E5
    JR REMOVE_PRINT_HANDS_FULL             ; 62B9: 18 1B

; Zero-terminated text. LD HL at $62D6, then CALL PRINT_STRING.
TEXT_HANDS_FULL:
    DB "I CANT. MY HANDS ARE FULL",$0D ; 62BB
    DB $00 ; 62D5

; Print remove-item capacity failure, restore saved HL and abandon the action list.
REMOVE_PRINT_HANDS_FULL:
    LD HL,TEXT_HANDS_FULL                  ; 62D6: 21 BB 62
    CALL PRINT_STRING                      ; 62D9: CD 26 69
    POP HL                                 ; 62DC: E1
    JP ACT_RESTART_AUTO_RULES              ; 62DD: C3 75 65

; Set selected item's location to $FE and increment HELD_COUNT, then continue the current action bytecode list.
REMOVE_MARK_HELD:
    LD (HL),$FE                            ; 62E0: 36 FE
    INC (IX+$01)                           ; 62E2: DD 34 01
    JP ACTION_CONTINUE                     ; 62E5: C3 33 64

; ------------------------------------------------------------------------
; ACT_GET - Pick up an object from the current room.
; Input: PARAMETER is the object ID.
; Notes: Rejects HELD_COUNT exactly equal to MAX_HELD_ITEMS before
; checking the object's location.
;
; Dispatch $02: Take item in current room; enforce six-held-item limit.
; ------------------------------------------------------------------------
ACT_GET:
    LD A,(IX+$01)                          ; 62E8: DD 7E 01
    CP MAX_HELD_ITEMS                      ; 62EB: FE 06
    JR NZ,GET_CHECK_ITEM_HERE              ; 62ED: 20 24
    PUSH HL                                ; 62EF: E5
    JR GET_PRINT_CARRY_LIMIT               ; 62F0: 18 17

; Zero-terminated text. LD HL at $6309, then CALL PRINT_STRING.
TEXT_CARRY_LIMIT:
    DB "I CANT CARRY ANY MORE",$0D ; 62F2
    DB $00 ; 6308

; Print carry-limit response when HELD_COUNT equals six; restore saved HL and abandon the action list.
GET_PRINT_CARRY_LIMIT:
    LD HL,TEXT_CARRY_LIMIT                 ; 6309: 21 F2 62
    CALL PRINT_STRING                      ; 630C: CD 26 69
    POP HL                                 ; 630F: E1
    JP ACT_RESTART_AUTO_RULES              ; 6310: C3 75 65

; Fetch selected object's location; if in current room mark it held, increment HELD_COUNT and continue actions.
GET_CHECK_ITEM_HERE:
    CALL GET_ITEM_LOCATION                 ; 6313: CD 87 61
    CP (IX-$01)                            ; 6316: DD BE FF
    JR NZ,GET_CHECK_ALREADY_OWNED          ; 6319: 20 08
    LD (HL),$FE                            ; 631B: 36 FE
    INC (IX+$01)                           ; 631D: DD 34 01
    JP ACTION_CONTINUE                     ; 6320: C3 33 64

; Item is not in current room. Worn/held locations select already-have response; any other location reports not-here and abandons actions.
GET_CHECK_ALREADY_OWNED:
    CP $FD                                 ; 6323: FE FD
    JR Z,GET_REJECT_ALREADY_OWNED          ; 6325: 28 22
    CP $FE                                 ; 6327: FE FE
    JR Z,GET_REJECT_ALREADY_OWNED          ; 6329: 28 1E
    LD HL,TEXT_ITEM_NOT_HERE               ; 632B: 21 34 63
    CALL PRINT_STRING                      ; 632E: CD 26 69
    JP ACT_RESTART_AUTO_RULES              ; 6331: C3 75 65

; Zero-terminated text. LD HL at $632B, then CALL PRINT_STRING.
TEXT_ITEM_NOT_HERE:
    DB "I DON'T SEE IT HERE",$0D ; 6334
    DB $00 ; 6348

; Save selected item-list HL and branch over the already-have text to its print body.
GET_REJECT_ALREADY_OWNED:
    PUSH HL                                ; 6349: E5
    JR GET_PRINT_ALREADY_OWNED             ; 634A: 18 13

; Zero-terminated text. LD HL at $635F, then CALL PRINT_STRING.
TEXT_ALREADY_HAVE:
    DB "I ALREADY HAVE IT",$0D ; 634C
    DB $00 ; 635E

; Print already-have response, restore saved HL and abandon the action list.
GET_PRINT_ALREADY_OWNED:
    LD HL,TEXT_ALREADY_HAVE                ; 635F: 21 4C 63
    CALL PRINT_STRING                      ; 6362: CD 26 69
    POP HL                                 ; 6365: E1
    JP ACT_RESTART_AUTO_RULES              ; 6366: C3 75 65

; ------------------------------------------------------------------------
; ACT_DROP - Put a carried or worn object down in the current room.
; Input: PARAMETER is the object ID.
;
; Dispatch $03: Move held/worn item to current room; adjust held count for
; held items.
; ------------------------------------------------------------------------
ACT_DROP:
    CALL GET_ITEM_LOCATION                 ; 6369: CD 87 61
    CP (IX-$01)                            ; 636C: DD BE FF
    JR NZ,DROP_CHECK_OWNERSHIP             ; 636F: 20 1D

; Save selected item-list HL and select not-held response; used when object is already in the room or neither held nor worn.
DROP_REJECT_NOT_OWNED:
    PUSH HL                                ; 6371: E5
    JR DROP_PRINT_NOT_OWNED                ; 6372: 18 10

; Zero-terminated text. LD HL at $6384, then CALL PRINT_STRING.
TEXT_DROP_NOT_HELD:
    DB "I DONT HAVE IT",$0D ; 6374
    DB $00 ; 6383

; Print drop failure, restore saved HL and abandon the action list.
DROP_PRINT_NOT_OWNED:
    LD HL,TEXT_DROP_NOT_HELD               ; 6384: 21 74 63
    CALL PRINT_STRING                      ; 6387: CD 26 69
    POP HL                                 ; 638A: E1
    JP ACT_RESTART_AUTO_RULES              ; 638B: C3 75 65

; Accept worn item without changing HELD_COUNT; held item decrements the count; other locations reject the drop.
DROP_CHECK_OWNERSHIP:
    CP $FD                                 ; 638E: FE FD
    JR Z,DROP_PLACE_IN_ROOM                ; 6390: 28 07
    CP $FE                                 ; 6392: FE FE
    JR NZ,DROP_REJECT_NOT_OWNED            ; 6394: 20 DB
    DEC (IX+$01)                           ; 6396: DD 35 01

; Store CURRENT_ROOM in the selected item's location byte, then resume the action bytecode list.
DROP_PLACE_IN_ROOM:
    LD A,(IX-$01)                          ; 6399: DD 7E FF
    LD (HL),A                              ; 639C: 77
    JP ACTION_CONTINUE                     ; 639D: C3 33 64

; ------------------------------------------------------------------------
; ACT_WEAR - Put on an object that the player is carrying.
; Input: PARAMETER is the object ID.
;
; Dispatch $04: Move held item to worn; decrement held count.
; ------------------------------------------------------------------------
ACT_WEAR:
    CALL GET_ITEM_LOCATION                 ; 63A0: CD 87 61
    CP $FE                                 ; 63A3: FE FE
    JR NZ,WEAR_CHECK_ALREADY_WORN          ; 63A5: 20 08
    LD (HL),$FD                            ; 63A7: 36 FD
    DEC (IX+$01)                           ; 63A9: DD 35 01
    JP ACTION_CONTINUE                     ; 63AC: C3 33 64

; Item was not held. Location $FD prints already-wearing; any other location selects not-held failure.
WEAR_CHECK_ALREADY_WORN:
    CP $FD                                 ; 63AF: FE FD
    JR NZ,WEAR_REJECT_NOT_HELD             ; 63B1: 20 26
    PUSH HL                                ; 63B3: E5
    JR WEAR_PRINT_ALREADY_WORN             ; 63B4: 18 19

; Zero-terminated text. LD HL at $63CF, then CALL PRINT_STRING.
TEXT_ALREADY_WEARING:
    DB "I AM ALREADY WEARING IT",$0D ; 63B6
    DB $00 ; 63CE

; Print already-wearing response, restore saved HL and abandon the action list.
WEAR_PRINT_ALREADY_WORN:
    LD HL,TEXT_ALREADY_WEARING             ; 63CF: 21 B6 63
    CALL PRINT_STRING                      ; 63D2: CD 26 69
    POP HL                                 ; 63D5: E1
    JP ACT_RESTART_AUTO_RULES              ; 63D6: C3 75 65

; Save selected item-list HL and select wear-specific not-held response.
WEAR_REJECT_NOT_HELD:
    PUSH HL                                ; 63D9: E5
    JR WEAR_PRINT_NOT_HELD                 ; 63DA: 18 10

; Zero-terminated text. LD HL at $63EC, then CALL PRINT_STRING.
TEXT_WEAR_NOT_HELD:
    DB "I DONT HAVE IT",$0D ; 63DC
    DB $00 ; 63EB

; Print wear-specific not-held response, restore saved HL and abandon the action list.
WEAR_PRINT_NOT_HELD:
    LD HL,TEXT_WEAR_NOT_HELD               ; 63EC: 21 DC 63
    CALL PRINT_STRING                      ; 63EF: CD 26 69
    POP HL                                 ; 63F2: E1
    JP ACT_RESTART_AUTO_RULES              ; 63F3: C3 75 65

; ------------------------------------------------------------------------
; ACT_MESSAGE - Display one of the game's numbered messages.
; Input: PARAMETER is the message ID.
;
; Dispatch $05: Print indexed message via pointer table at $7C67.
; ------------------------------------------------------------------------
ACT_MESSAGE:
    LD HL,MESSAGE_POINTERS                 ; 63F6: 21 67 7C
    LD B,$00                               ; 63F9: 06 00
    LD C,(IX-$07)                          ; 63FB: DD 4E F9
    ADD HL,BC                              ; 63FE: 09
    ADD HL,BC                              ; 63FF: 09
    LD E,(HL)                              ; 6400: 5E
    INC HL                                 ; 6401: 23
    LD D,(HL)                              ; 6402: 56
    EX DE,HL                               ; 6403: EB
    CALL PRINT_STRING                      ; 6404: CD 26 69
    JR ACTION_CONTINUE                     ; 6407: 18 2A

; ------------------------------------------------------------------------
; ACT_REDESCRIBE - Restart room display after a rule changes the player's
; situation.
;
; Dispatch $06: Unwind action context and return to MAIN to redisplay
; room.
; ------------------------------------------------------------------------
ACT_REDESCRIBE:
    POP BC                                 ; 6409: C1
    POP HL                                 ; 640A: E1
    JP MAIN                                ; 640B: C3 7D 5E

; ------------------------------------------------------------------------
; ACT_AUTO - Finish the current action list and restart automatic rules.
; Notes: Restore saved BC and HL, then jump to PROCESS_AUTO_RULES. This
; body is byte-identical to ACT_RESTART_AUTO_RULES at $6575.
;
; Dispatch $07: Discard the current action list and start at the first
; automatic rule. Byte-for-byte copy of ACT_RESTART_AUTO_RULES.
; ------------------------------------------------------------------------
ACT_AUTO:
    POP BC                                 ; 640E: C1
    POP HL                                 ; 640F: E1
    JP PROCESS_AUTO_RULES                  ; 6410: C3 3A 5F

; ------------------------------------------------------------------------
; ACT_GOTO - Move the player to a room selected by a game rule.
; Input: PARAMETER is the destination room ID.
;
; Dispatch $08: Set current room from parameter and continue action list.
; ------------------------------------------------------------------------
ACT_GOTO:
    LD A,(IX-$07)                          ; 6413: DD 7E F9
    LD (IX-$01),A                          ; 6416: DD 77 FF
    JR ACTION_CONTINUE                     ; 6419: 18 18

; ------------------------------------------------------------------------
; ACT_SET_FLAG - Turn on a game flag by storing $FF.
; Input: PARAMETER is the game-variable index.
;
; Dispatch $09: Set indexed variable to $FF.
; ------------------------------------------------------------------------
ACT_SET_FLAG:
    LD HL,GAME_VARIABLES                   ; 641B: 21 08 5E
    LD B,$00                               ; 641E: 06 00
    LD C,(IX-$07)                          ; 6420: DD 4E F9
    ADD HL,BC                              ; 6423: 09
    LD (HL),$FF                            ; 6424: 36 FF
    JR ACTION_CONTINUE                     ; 6426: 18 0B

; ------------------------------------------------------------------------
; ACT_CLEAR_FLAG - Turn off a game flag by storing zero.
; Input: PARAMETER is the game-variable index.
;
; Dispatch $0A: Set indexed variable to zero.
; ------------------------------------------------------------------------
ACT_CLEAR_FLAG:
    LD HL,GAME_VARIABLES                   ; 6428: 21 08 5E
    LD B,$00                               ; 642B: 06 00
    LD C,(IX-$07)                          ; 642D: DD 4E F9
    ADD HL,BC                              ; 6430: 09
    LD (HL),$00                            ; 6431: 36 00

; ------------------------------------------------------------------------
; ACTION_CONTINUE - Continue with the next action in the same rule.
; Notes: Pop the action operand pointer into BC and the next rule pointer
; into HL. Advance BC over the one-byte operand and jump to NEXT_ACTION.
;
; Restore BC/HL action context; advance bytecode past parameter and
; dispatch next opcode.
; ------------------------------------------------------------------------
ACTION_CONTINUE:
    POP BC                                 ; 6433: C1
    POP HL                                 ; 6434: E1
    INC BC                                 ; 6435: 03
    JP NEXT_ACTION                         ; 6436: C3 68 61

; ------------------------------------------------------------------------
; ACT_SWAP - Exchange the locations of two consecutive object states.
; Input: PARAMETER selects the first of the two object IDs.
; Notes: Used for alternate descriptions such as the switch and landing
; light states.
;
; Dispatch $0B: Swap location of selected object and following object.
; ------------------------------------------------------------------------
ACT_SWAP:
    CALL GET_ITEM_LOCATION                 ; 6439: CD 87 61
    INC HL                                 ; 643C: 23
    LD B,(HL)                              ; 643D: 46
    LD (HL),A                              ; 643E: 77
    DEC HL                                 ; 643F: 2B
    LD (HL),B                              ; 6440: 70
    JR ACTION_CONTINUE                     ; 6441: 18 F0

; ------------------------------------------------------------------------
; ACT_END_GAME - Finish the current game and offer another attempt.
; Notes: Used by both death scripts and the successful aircraft-carrier
; ending.
;
; Dispatch $0C: End current game at retry prompt; shared by fatal and
; successful scripts. Carrier victory verified in walkthrough.
; ------------------------------------------------------------------------
ACT_END_GAME:
    JP GAME_OVER                           ; 6443: C3 F0 64

; ------------------------------------------------------------------------
; ACT_OK - Acknowledge a completed command with OK and finish its action
; list.
;
; Dispatch $0D: Print OK and abandon current action list.
; ------------------------------------------------------------------------
ACT_OK:
    PUSH HL                                ; 6446: E5
    JR ACTION_PRINT_OK                     ; 6447: 18 06

; Zero-terminated text. LD HL at $644F, then CALL PRINT_STRING.
TEXT_OK:
    DB "OK..",$0D ; 6449
    DB $00 ; 644E

; Print OK, restore saved HL and finish the action list through ACT_RESTART_AUTO_RULES.
ACTION_PRINT_OK:
    LD HL,TEXT_OK                          ; 644F: 21 49 64
    CALL PRINT_STRING                      ; 6452: CD 26 69
    POP HL                                 ; 6455: E1
    JP ACT_RESTART_AUTO_RULES              ; 6456: C3 75 65

; ------------------------------------------------------------------------
; ACT_QUIT - Offer to save the game, then continue or finish playing.
;
; Dispatch $0E: Offer cassette save, optional continuation, then game-
; over/retry prompt.
; ------------------------------------------------------------------------
ACT_QUIT:
    PUSH HL                                ; 6459: E5
    JR QUIT_ASK_SAVE                       ; 645A: 18 1F

; Zero-terminated text. LD HL at $647B, then CALL PRINT_STRING.
TEXT_SAVE_PROMPT:
    DB "DO YOU WANT TO SAVE THE GAME?",$0D ; 645C
    DB $00 ; 647A

; Print save prompt and read response. Non-Y goes to GAME_OVER; Y saves IX and prepares the first cassette record.
QUIT_ASK_SAVE:
    LD HL,TEXT_SAVE_PROMPT                 ; 647B: 21 5C 64
    CALL PRINT_STRING                      ; 647E: CD 26 69
    POP HL                                 ; 6481: E1
    CALL GETCH                             ; 6482: CD 98 68
    CP $59                                 ; 6485: FE 59
    JR NZ,GAME_OVER                        ; 6487: 20 67
    PUSH IX                                ; 6489: DD E5
    LD IX,SCRATCH_FLAG                     ; 648B: DD 21 06 5E
    LD DE,SAVE_FIRST_RECORD_BYTES          ; 648F: 11 2B 00
    PUSH HL                                ; 6492: E5
    JR SAVE_WRITE_RECORDS                  ; 6493: 18 10

; Zero-terminated text. LD HL at $64A5, then CALL PRINT_STRING.
TEXT_SAVE_READY_CASSETTE:
    DB "READY CASSETTE",$0D ; 6495
    DB $00 ; 64A4

; Wait for cassette-ready input. Request 43 bytes from $5E06 and then 50 object-location bytes, both with sync $FF. Restore IX and ask whether to continue. Neither firmware result is checked.
SAVE_WRITE_RECORDS:
    LD HL,TEXT_SAVE_READY_CASSETTE         ; 64A5: 21 95 64
    CALL PRINT_STRING                      ; 64A8: CD 26 69
    POP HL                                 ; 64AB: E1
    CALL GETCH                             ; 64AC: CD 98 68
    LD A,$FF                               ; 64AF: 3E FF
    SCF                                    ; 64B1: 37
    CALL CPC_CAS_WRITE                     ; 64B2: CD B6 9E
    LD IX,ITEM_ROOMS                       ; 64B5: DD 21 7C 75
    LD DE,CASSETTE_ITEM_RECORD_BYTES       ; 64B9: 11 32 00
    LD A,$FF                               ; 64BC: 3E FF
    SCF                                    ; 64BE: 37
    CALL CPC_CAS_WRITE                     ; 64BF: CD B6 9E
    POP IX                                 ; 64C2: DD E1
    PUSH HL                                ; 64C4: E5
    JR QUIT_ASK_CONTINUE                   ; 64C5: 18 1A

; Zero-terminated text. LD HL at $64E1, then CALL PRINT_STRING.
TEXT_CONTINUE_PROMPT:
    DB "DO YOU WISH TO CONTINUE?",$0D ; 64C7
    DB $00 ; 64E0

; Print continuation prompt and read response. Y terminates current action list back to automatic rules; other responses fall into GAME_OVER.
QUIT_ASK_CONTINUE:
    LD HL,TEXT_CONTINUE_PROMPT             ; 64E1: 21 C7 64
    CALL PRINT_STRING                      ; 64E4: CD 26 69
    POP HL                                 ; 64E7: E1
    CALL GETCH                             ; 64E8: CD 98 68
    CP $59                                 ; 64EB: FE 59
    JP Z,ACT_RESTART_AUTO_RULES            ; 64ED: CA 75 65

; ------------------------------------------------------------------------
; GAME_OVER - Ask whether the player wants to start another game.
;
; Ask whether to retry after an ending or QUIT. MCP verified X repeats the
; answer prompt, Y restarts through the briefing, and N reaches $0000 then
; returns to BASIC.
; ------------------------------------------------------------------------
GAME_OVER:
    PUSH HL                                ; 64F0: E5
    JR GAME_OVER_PRINT_RETRY               ; 64F1: 18 1B

; Zero-terminated text. LD HL at $650E, then CALL PRINT_STRING.
TEXT_RETRY_PROMPT:
    DB "DO YOU WISH TO TRY AGAIN?",$0D ; 64F3
    DB $00 ; 650D

; Print retry question, restore saved HL and enter the YES/NO input loop.
GAME_OVER_PRINT_RETRY:
    LD HL,TEXT_RETRY_PROMPT                ; 650E: 21 F3 64
    CALL PRINT_STRING                      ; 6511: CD 26 69
    POP HL                                 ; 6514: E1

; Save HL before skipping embedded YES/NO text. Invalid answers branch here to repeat this prompt, not the whole retry question.
GAME_OVER_REPEAT_YES_NO:
    PUSH HL                                ; 6515: E5
    JR GAME_OVER_READ_YES_NO               ; 6516: 18 12

; Zero-terminated text. LD HL at $652A, then CALL PRINT_STRING.
TEXT_YES_OR_NO:
    DB "ANSWER YES OR NO",$0D ; 6518
    DB $00 ; 6529

; Print YES/NO prompt and read one character. Y jumps to INIT and starts the briefing again. N jumps to $0000 and returns to CPC BASIC. X was observed to repeat only the answer prompt.
GAME_OVER_READ_YES_NO:
    LD HL,TEXT_YES_OR_NO                   ; 652A: 21 18 65
    CALL PRINT_STRING                      ; 652D: CD 26 69
    POP HL                                 ; 6530: E1
    CALL GETCH                             ; 6531: CD 98 68
    NOP                                    ; 6534: 00
    NOP                                    ; 6535: 00
    NOP                                    ; 6536: 00
    CP $59                                 ; 6537: FE 59
    JP Z,INIT                              ; 6539: CA 2C 5E
    CP $4E                                 ; 653C: FE 4E
    JP Z,$0000                             ; 653E: CA 00 00
    JR GAME_OVER_REPEAT_YES_NO             ; 6541: 18 D2

; ------------------------------------------------------------------------
; ACT_SET_VARIABLE - Assign a value from the action bytecode to a game
; variable.
; Input: PARAMETER is the variable index; an extra byte supplies its new
; value.
;
; Dispatch $0F: Consume an extra action-list byte as the selected variable
; value.
; ------------------------------------------------------------------------
ACT_SET_VARIABLE:
    POP BC                                 ; 6543: C1
    INC BC                                 ; 6544: 03
    PUSH BC                                ; 6545: C5
    LD A,(BC)                              ; 6546: 0A
    LD (OPCODE_INDEX),A                    ; 6547: 32 03 5E
    LD HL,GAME_VARIABLES                   ; 654A: 21 08 5E
    LD B,$00                               ; 654D: 06 00
    LD C,(IX-$07)                          ; 654F: DD 4E F9
    ADD HL,BC                              ; 6552: 09
    LD (HL),A                              ; 6553: 77
    JP ACTION_CONTINUE                     ; 6554: C3 33 64

; ------------------------------------------------------------------------
; ACT_CREATE - Make an object appear in the player's current room.
; Input: PARAMETER is the object ID.
; Notes: Overwrites the location directly. The handler leaves HELD_COUNT
; alone.
;
; Dispatch $10: Place selected object in current room.
; ------------------------------------------------------------------------
ACT_CREATE:
    LD HL,ITEM_ROOMS                       ; 6557: 21 7C 75
    LD B,$00                               ; 655A: 06 00
    LD C,(IX-$07)                          ; 655C: DD 4E F9
    ADD HL,BC                              ; 655F: 09
    LD A,(IX-$01)                          ; 6560: DD 7E FF
    LD (HL),A                              ; 6563: 77
    JP ACTION_CONTINUE                     ; 6564: C3 33 64

; ------------------------------------------------------------------------
; ACT_DESTROY - Remove an object from play.
; Input: PARAMETER is the object ID.
; Notes: Stores the nonexistent location code; this alone does not adjust
; HELD_COUNT.
;
; Dispatch $11: Set selected object location to $FC.
; ------------------------------------------------------------------------
ACT_DESTROY:
    LD HL,ITEM_ROOMS                       ; 6567: 21 7C 75
    LD B,$00                               ; 656A: 06 00
    LD C,(IX-$07)                          ; 656C: DD 4E F9
    ADD HL,BC                              ; 656F: 09
    LD (HL),$FC                            ; 6570: 36 FC
    JP ACTION_CONTINUE                     ; 6572: C3 33 64

; ------------------------------------------------------------------------
; ACT_RESTART_AUTO_RULES - Finish the current action list and restart
; automatic rules.
; Input: Stack holds the saved action operand pointer, then the next rule
; pointer.
; Notes: Pop BC and HL, then jump to PROCESS_AUTO_RULES. Live callers
; include the OK response and inventory handlers. The four dispatch slots
; have no referenced bytecode sites.
;
; Dispatch $14: Discard the current action list and start at the first
; automatic rule. Shared machine-code exit for inventory, OK and other
; action handlers.
; ------------------------------------------------------------------------
ACT_RESTART_AUTO_RULES:
    POP BC                                 ; 6575: C1
    POP HL                                 ; 6576: E1
    JP PROCESS_AUTO_RULES                  ; 6577: C3 3A 5F

; ------------------------------------------------------------------------
; ACT_ADD_SCORE - Add a packed-BCD amount to the player's score.
; Notes: Carry propagates from the low digit pair to the high pair. Values
; above 9999 wrap to four digits.
;
; Dispatch $12: Add a two-byte packed-BCD amount using ADD/ADC and DAA. No
; referenced rule uses this opcode.
; ------------------------------------------------------------------------
ACT_ADD_SCORE:
    LD A,(SCORE)                           ; 657A: 3A 2A 5E
    LD B,A                                 ; 657D: 47
    LD A,(PARAMETER)                       ; 657E: 3A 01 5E
    ADD A,B                                ; 6581: 80
    DAA                                    ; 6582: 27
    LD (SCORE),A                           ; 6583: 32 2A 5E
    POP HL                                 ; 6586: E1
    INC HL                                 ; 6587: 23
    PUSH HL                                ; 6588: E5
    LD A,(SCORE_HIGH_BCD)                  ; 6589: 3A 2B 5E
    ADC A,(HL)                             ; 658C: 8E
    DAA                                    ; 658D: 27
    LD (SCORE_HIGH_BCD),A                  ; 658E: 32 2B 5E
    JP ACT_RESTART_AUTO_RULES              ; 6591: C3 75 65

; Zero-terminated text. LD HL at $65A9, then CALL PRINT_STRING.
TEXT_SCORE_PREFIX:
    DB "YOU HAVE A SCORE OF ",$00 ; 6594

; ------------------------------------------------------------------------
; ACT_SCORE - Display the player's score as four decimal digits.
;
; Dispatch $13: Print two packed-BCD score bytes as four digits. No
; referenced rule uses this opcode.
; ------------------------------------------------------------------------
ACT_SCORE:
    LD HL,TEXT_SCORE_PREFIX                ; 65A9: 21 94 65
    CALL PRINT_STRING                      ; 65AC: CD 26 69
    LD A,(SCORE_HIGH_BCD)                  ; 65AF: 3A 2B 5E
    CALL PRINT_BCD_BYTE                    ; 65B2: CD C1 65
    LD A,(SCORE)                           ; 65B5: 3A 2A 5E
    CALL PRINT_BCD_BYTE                    ; 65B8: CD C1 65
    CALL PRINT_CR                          ; 65BB: CD FF 68
    JP ACT_RESTART_AUTO_RULES              ; 65BE: C3 75 65

; ------------------------------------------------------------------------
; PRINT_BCD_BYTE - Write the two decimal digits stored in one packed-BCD
; byte.
; Input: A contains the packed-BCD byte.
;
; Print high nibble then low nibble as decimal digit characters; used for
; packed-BCD score.
; ------------------------------------------------------------------------
PRINT_BCD_BYTE:
    PUSH AF                                ; 65C1: F5
    RRA                                    ; 65C2: 1F
    RRA                                    ; 65C3: 1F
    RRA                                    ; 65C4: 1F
    RRA                                    ; 65C5: 1F
    CALL PRINT_NIBBLE                      ; 65C6: CD CA 65
    POP AF                                 ; 65C9: F1

; ------------------------------------------------------------------------
; PRINT_NIBBLE - Write the low nibble of A as a digit character.
; Input: A supplies the low nibble; normal decimal callers use values
; 0..9.
;
; Mask low nibble, add ASCII zero and output preserving AF.
; ------------------------------------------------------------------------
PRINT_NIBBLE:
    PUSH AF                                ; 65CA: F5
    AND $0F                                ; 65CB: E6 0F
    ADD A,$30                              ; 65CD: C6 30
    CALL PUTCH                             ; 65CF: CD 7E 68
    POP AF                                 ; 65D2: F1
    RET                                    ; 65D3: C9

; ------------------------------------------------------------------------
; GET_TOKEN - Translate the next command word into its dictionary token.
; Input: HL points to the word.
; Result: A is the first matching token, or $FF; HL follows the copied
; prefix.
; Notes: Lookup uses up to four characters; callers skip any remaining
; word characters.
;
; Copy up to four characters from HL, pad spaces, scan combined dictionary
; at $7779; FIRST match wins. MCP probes: READ=$18, ATTA=$39, ZZZZ=$FF. HL
; returns after copied characters.
; ------------------------------------------------------------------------
GET_TOKEN:
    PUSH HL                                ; 65D4: E5
    LD HL,$2020                            ; 65D5: 21 20 20
    LD (TOKEN_BUFFER),HL                   ; 65D8: 22 26 5E
    LD ($5E28),HL                          ; 65DB: 22 28 5E
    POP HL                                 ; 65DE: E1
    LD DE,TOKEN_BUFFER                     ; 65DF: 11 26 5E
    LD B,$04                               ; 65E2: 06 04

; Copy up to four characters from input HL to TOKEN_BUFFER through DE; stop on space, zero or CR. Longer word tails are skipped by the caller.
TOKEN_COPY_CHARACTER:
    LD A,(HL)                              ; 65E4: 7E
    CP $20                                 ; 65E5: FE 20
    JR Z,TOKEN_BEGIN_DICTIONARY_SCAN       ; 65E7: 28 0D
    CP $00                                 ; 65E9: FE 00
    JR Z,TOKEN_BEGIN_DICTIONARY_SCAN       ; 65EB: 28 09
    CP $0D                                 ; 65ED: FE 0D
    JR Z,TOKEN_BEGIN_DICTIONARY_SCAN       ; 65EF: 28 05
    LD (DE),A                              ; 65F1: 12
    INC HL                                 ; 65F2: 23
    INC DE                                 ; 65F3: 13
    DJNZ TOKEN_COPY_CHARACTER              ; 65F4: 10 EE

; Save input continuation HL, select DICTIONARY, and push default result A=$FF before scanning entries.
TOKEN_BEGIN_DICTIONARY_SCAN:
    PUSH HL                                ; 65F6: E5
    LD HL,DICTIONARY                       ; 65F7: 21 79 77
    LD A,$FF                               ; 65FA: 3E FF
    PUSH AF                                ; 65FC: F5

; Clear mismatch flag IX-2, set four-character comparison count B and reset DE to TOKEN_BUFFER for the current dictionary entry.
TOKEN_BEGIN_ENTRY_COMPARE:
    LD (IX-$02),$00                        ; 65FD: DD 36 FE 00
    LD B,$04                               ; 6601: 06 04
    LD DE,TOKEN_BUFFER                     ; 6603: 11 26 5E

; Dictionary $FF sentinel finishes lookup; otherwise compare one character and latch mismatch flag if different.
TOKEN_COMPARE_CHARACTER:
    LD A,(HL)                              ; 6606: 7E
    CP $FF                                 ; 6607: FE FF
    JR Z,TOKEN_RETURN_RESULT               ; 6609: 28 15
    LD A,(DE)                              ; 660B: 1A
    CP (HL)                                ; 660C: BE
    JR Z,TOKEN_ADVANCE_COMPARISON          ; 660D: 28 04
    LD (IX-$02),$01                        ; 660F: DD 36 FE 01

; Advance dictionary and token-buffer pointers; after four comparisons, mismatch skips token byte while a match replaces the default saved result with entry token.
TOKEN_ADVANCE_COMPARISON:
    INC HL                                 ; 6613: 23
    INC DE                                 ; 6614: 13
    DJNZ TOKEN_COMPARE_CHARACTER           ; 6615: 10 EF
    XOR A                                  ; 6617: AF
    CP (IX-$02)                            ; 6618: DD BE FE
    JR NZ,TOKEN_ADVANCE_ENTRY              ; 661B: 20 06
    POP AF                                 ; 661D: F1
    LD A,(HL)                              ; 661E: 7E
    PUSH AF                                ; 661F: F5

; Pop token into A and restore input continuation HL, then RET. B/C/DE and comparison flag are not restored.
TOKEN_RETURN_RESULT:
    POP AF                                 ; 6620: F1
    POP HL                                 ; 6621: E1
    RET                                    ; 6622: C9

; HL is on a mismatched entry's token byte; skip it to reach the next four-character dictionary word.
TOKEN_ADVANCE_ENTRY:
    INC HL                                 ; 6623: 23
    JR TOKEN_BEGIN_ENTRY_COMPARE           ; 6624: 18 D7

; ------------------------------------------------------------------------
; LOAD_GAME - Read a saved game from cassette into the working game state.
; Notes: Requests 41 state bytes and 50 object-location bytes. Restores IX
; and returns after both calls regardless of their status. SAVE writes 43
; state bytes.
;
; Restore entry from startup prompt. The empty-deck MCP probe returned
; after Escape with both destination ranges unchanged.
; ------------------------------------------------------------------------
LOAD_GAME:
    PUSH HL                                ; 6626: E5
    JR LOAD_READ_RECORDS                   ; 6627: 18 10

; Zero-terminated text. LD HL at $6639, then CALL PRINT_STRING.
TEXT_LOAD_READY_CASSETTE:
    DB "READY CASSETTE",$0D ; 6629
    DB $00 ; 6638

; Wait for cassette-ready input, then request 41 bytes into $5E06 and 50 object-location bytes, both with sync $FF. MCP confirmed the first record can report a CRC error after writing its 41 bytes. The game still reads the next record, restores IX and returns.
LOAD_READ_RECORDS:
    LD HL,TEXT_LOAD_READY_CASSETTE         ; 6639: 21 29 66
    CALL PRINT_STRING                      ; 663C: CD 26 69
    POP HL                                 ; 663F: E1
    CALL GETCH                             ; 6640: CD 98 68
    PUSH IX                                ; 6643: DD E5
    LD IX,SCRATCH_FLAG                     ; 6645: DD 21 06 5E
    LD DE,RESTORE_FIRST_RECORD_BYTES       ; 6649: 11 29 00
    LD A,$FF                               ; 664C: 3E FF
    SCF                                    ; 664E: 37
    CALL CPC_CAS_READ                      ; 664F: CD BD 9E
    LD IX,ITEM_ROOMS                       ; 6652: DD 21 7C 75
    LD DE,CASSETTE_ITEM_RECORD_BYTES       ; 6656: 11 32 00
    LD A,$FF                               ; 6659: 3E FF
    SCF                                    ; 665B: 37
    CALL CPC_CAS_READ                      ; 665C: CD BD 9E
    POP IX                                 ; 665F: DD E1
    RET                                    ; 6661: C9

; Clear screen, print WELCOME_TEXT and tail-call GETCH. Matches the older intro sequence in the Planet of Death reference. CPC INIT calls INSTRUCTIONS at $9EC5 instead.
RESIDUAL_SHOW_TITLE_AND_WAIT:
    CALL CLEAR_SCREEN                      ; 6662: CD 07 69
    LD HL,WELCOME_TEXT                     ; 6665: 21 6E 66
    CALL PRINT_STRING                      ; 6668: CD 26 69
    JP GETCH                               ; 666B: C3 98 68

; Welcome title ends at $6699; mission text is a separate string at $669A.
WELCOME_TEXT:
    DB "WELCOME TO ESPIONAGE ISLAND",$0D ; 666E
    DB "(ADVENTURE 'D')",$00 ; 668A

; Mission briefing string, separately printed by CPC instructions wrapper.
MISSION_TEXT:
    DB "YOU HAVE BEEN SENT ON A RECONNAISSANCE",$0D ; 669A
    DB "MISSION TO OBSERVE AN ENEMY ISLAND.",$0D ; 66C1
    DB "SOMEWHERE HIDDEN ON THE ISLAND IS A",$0D ; 66E5
    DB "SECRET. YOUR MISSION IS TO OBSERVE THE",$0D ; 6709
    DB "ISLAND. HOWEVER ONE OF YOUR ENGINES IS",$0D ; 6730
    DB "HIT BY ENEMY FIRE AND YOU ARE FORCED TO ABANDON YOUR PLANE.",$0D ; 6757
    DB "YOUR ADVENTURE BEGINS IN THE PLANE AND",$0D ; 6793
    DB "LEADS TO THE HEART OF THE ENEMY",$0D ; 67BA
    DB "STRONGHOLD. YOU MUST THEN RETURN TO",$0D ; 67DA
    DB "YOUR AIRCRAFT CARRIER, BUT BEWARE, YOUR SIDE MAY BE FOOLED BY YO" ; 67FE
    DB "UR DISGUISE",$0D ; 683E
    DB $0D ; 684A
    DB "DEDICATED TO LIZ,KATH & TONE",$0D ; 684B
    DB "HIT ANY KEY TO START",$0D ; 6868
    DB $00 ; 687D

; ------------------------------------------------------------------------
; PUTCH - Write a character to the screen through the CPC output routine.
; Input: A is the character or control code.
;
; Jump to the CPC firmware output wrapper. The 23 bytes after the jump are
; zero fill up to GETCH.
; ------------------------------------------------------------------------
PUTCH:
    JP CPC_PUTCH                           ; 687E: C3 50 9E

; Captured zero fill between the PUTCH jump and GETCH at $6898. The old entry jumps directly to CPC_PUTCH.
CPC_PUTCH_PATCH_ZERO_FILL:
    DS 23,$00 ; 6881: captured zero fill

; ------------------------------------------------------------------------
; GETCH - Wait for a keyboard character and apply the game's character
; filter.
; Result: A contains the accepted character, with the original case
; conversion applied.
; Notes: Rejected codes loop without reading another key; this captured
; behavior is preserved.
;
; Fetch one firmware character then enter GETCH_FILTER_CHARACTER.
; A=$60..$8F is reduced by $20; rejected values loop without another
; firmware read. See routine-notes.md for MCP probes; no binary fix
; applied.
; ------------------------------------------------------------------------
GETCH:
    CALL CPC_GETCH                         ; 6898: CD 7B 9E
    NOP                                    ; 689B: 00

; Validate A returned by firmware. Rejected values loop WITHOUT fetching another key. Values $60..$8F subtract $20, including nonletters. MCP probes: $61 returns $41; $0C unchanged; $00/$90 loop for 4096 T-states.
GETCH_FILTER_CHARACTER:
    NOP                                    ; 689C: 00
    NOP                                    ; 689D: 00
    NOP                                    ; 689E: 00
    OR A                                   ; 689F: B7
    JR Z,GETCH_FILTER_CHARACTER            ; 68A0: 28 FA
    CP $90                                 ; 68A2: FE 90
    JR NC,GETCH_FILTER_CHARACTER           ; 68A4: 30 F6
    CP $0C                                 ; 68A6: FE 0C
    JR C,GETCH_FILTER_CHARACTER            ; 68A8: 38 F2
    CP $60                                 ; 68AA: FE 60
    RET C                                  ; 68AC: D8
    SUB $20                                ; 68AD: D6 20
    RET                                    ; 68AF: C9

; Residual port polling also present in the Planet of Death reference. Test bit 0 on $7FFE and $FEFE. Return Z set if either bit is high, clear if both are low. No established CPC caller.
SPECTRUM_TEST_KEYBOARD_PAIR:
    PUSH DE                                ; 68B0: D5
    LD D,A                                 ; 68B1: 57
    LD A,$7F                               ; 68B2: 3E 7F
    IN A,($FE)                             ; 68B4: DB FE
    RRA                                    ; 68B6: 1F
    JR C,SPECTRUM_KEY_PAIR_NOT_BOTH_PRESSED ; 68B7: 38 0D
    LD A,$FE                               ; 68B9: 3E FE
    IN A,($FE)                             ; 68BB: DB FE
    RRA                                    ; 68BD: 1F
    JR C,SPECTRUM_KEY_PAIR_NOT_BOTH_PRESSED ; 68BE: 38 06
    LD A,$01                               ; 68C0: 3E 01
    OR A                                   ; 68C2: B7

; Restore the caller's A and DE while retaining the result flags.
SPECTRUM_RESTORE_KEY_TEST_REGISTERS:
    LD A,D                                 ; 68C3: 7A
    POP DE                                 ; 68C4: D1
    RET                                    ; 68C5: C9

; Set Z on either high input bit, then restore A and DE before returning.
SPECTRUM_KEY_PAIR_NOT_BOTH_PRESSED:
    XOR A                                  ; 68C6: AF
    JR SPECTRUM_RESTORE_KEY_TEST_REGISTERS ; 68C7: 18 FA

; ------------------------------------------------------------------------
; READ_LINE - Read and echo an editable line of keyboard input.
; Input: HL points to a buffer with space for 32 characters plus a zero
; byte.
; Result: The buffer contains zero-terminated input; HL returns to its
; original start.
; Notes: CR finishes the line. In the MCP emulator Ctrl+L invokes
; deletion, while DEL inserts an underscore when there is space. See
; analysis/runtime.md.
;
; Read echoed command into HL buffer, handle delete ($0C), finish on CR.
; Reference ZX_GETLN equivalent.
; ------------------------------------------------------------------------
READ_LINE:
    PUSH HL                                ; 68C9: E5
    LD B,$20                               ; 68CA: 06 20

; Keep current buffer position zero-terminated, read one character, and dispatch delete ($0C) or ordinary echo/input. B is remaining capacity (initially 32).
READ_LINE_NEXT_CHARACTER:
    LD (HL),$00                            ; 68CC: 36 00
    CALL GETCH                             ; 68CE: CD 98 68
    CP LINE_EDIT_DELETE_CODE               ; 68D1: FE 0C
    JR NZ,READ_LINE_ECHO_AND_STORE         ; 68D3: 20 18
    LD A,$20                               ; 68D5: 3E 20
    CP B                                   ; 68D7: B8
    JR Z,READ_LINE_NEXT_CHARACTER          ; 68D8: 28 F2
    INC B                                  ; 68DA: 04
    DEC HL                                 ; 68DB: 2B

; Output backspace-space-backspace. Used after deleting a stored byte and to erase the echo of an extra character when the buffer is full.
READ_LINE_ERASE_ECHO:
    LD A,$08                               ; 68DC: 3E 08
    CALL PUTCH                             ; 68DE: CD 7E 68
    LD A,$20                               ; 68E1: 3E 20
    CALL PUTCH                             ; 68E3: CD 7E 68
    LD A,$08                               ; 68E6: 3E 08
    CALL PUTCH                             ; 68E8: CD 7E 68
    JR READ_LINE_NEXT_CHARACTER            ; 68EB: 18 DF

; Echo A. CR returns original buffer pointer; otherwise store and advance if B is nonzero, or erase the excess echo if full.
READ_LINE_ECHO_AND_STORE:
    CALL PUTCH                             ; 68ED: CD 7E 68
    CP $0D                                 ; 68F0: FE 0D
    JR Z,READ_LINE_RETURN_BUFFER           ; 68F2: 28 09
    INC B                                  ; 68F4: 04
    DEC B                                  ; 68F5: 05
    JR Z,READ_LINE_ERASE_ECHO              ; 68F6: 28 E4
    DEC B                                  ; 68F8: 05
    LD (HL),A                              ; 68F9: 77
    INC HL                                 ; 68FA: 23
    JR READ_LINE_NEXT_CHARACTER            ; 68FB: 18 CF

; Restore original buffer-start HL saved by READ_LINE and return; terminating zero was maintained before fetching CR.
READ_LINE_RETURN_BUFFER:
    POP HL                                 ; 68FD: E1
    RET                                    ; 68FE: C9

; ------------------------------------------------------------------------
; PRINT_CR - Start a new line of screen text.
; Preserves: AF.
;
; Output carriage return preserving AF.
; ------------------------------------------------------------------------
PRINT_CR:
    PUSH AF                                ; 68FF: F5
    LD A,$0D                               ; 6900: 3E 0D
    CALL PUTCH                             ; 6902: CD 7E 68
    POP AF                                 ; 6905: F1
    RET                                    ; 6906: C9

; ------------------------------------------------------------------------
; CLEAR_SCREEN - Clear the game display and reset its text-formatting
; state.
;
; Preserve HL/DE/BC/AF; call CPC_SET_MODE; reset character counter. Mode
; reset also clears screen.
; ------------------------------------------------------------------------
CLEAR_SCREEN:
    PUSH HL                                ; 6907: E5
    PUSH DE                                ; 6908: D5
    PUSH BC                                ; 6909: C5
    PUSH AF                                ; 690A: F5
    CALL CPC_SET_MODE                      ; 690B: CD 9D 9E
    CALL RESET_COLUMNS                     ; 690E: CD 16 69
    POP AF                                 ; 6911: F1
    POP BC                                 ; 6912: C1
    POP DE                                 ; 6913: D1
    POP HL                                 ; 6914: E1
    RET                                    ; 6915: C9

; ------------------------------------------------------------------------
; RESET_COLUMNS - Reset the legacy remaining-column counter to 32.
;
; Store $20 in legacy remaining-column counter.
; ------------------------------------------------------------------------
RESET_COLUMNS:
    LD A,$20                               ; 6916: 3E 20
    LD (CHARS_REMAINING),A                 ; 6918: 32 25 69
    RET                                    ; 691B: C9

; ------------------------------------------------------------------------
; PRINT_SPACE - Write a space and reduce the legacy column count.
; Input: A contains the current count.
; Result: A contains the count minus one.
;
; Print space via CPC output wrapper, decrement A.
; ------------------------------------------------------------------------
PRINT_SPACE:
    PUSH AF                                ; 691C: F5
    LD A,$20                               ; 691D: 3E 20
    CALL CPC_PUTCH                         ; 691F: CD 50 9E
    POP AF                                 ; 6922: F1
    DEC A                                  ; 6923: 3D
    RET                                    ; 6924: C9

; Mutable legacy 32-column counter. The subtraction can underflow. The remainder controls the synthesized space after each word. CPC firmware maintains its own cursor.
CHARS_REMAINING:
    DB $DB ; 6925 .

; ------------------------------------------------------------------------
; PRINT_STRING - Write a zero-terminated string to the screen.
; Input: HL points to the string; $0D marks a newline.
; Result: HL advances past the terminating zero.
; Notes: The CPC firmware wraps at 40 columns in mode 1. The retained
; 32-column counter still controls whether a space follows each word. A
; zero remainder suppresses that space. See analysis/runtime.md.
;
; Scan words and emit characters. Legacy wrap call at $694E is NOPed. A
; string CR emits LF and CR without resetting CHARS_REMAINING.
; ------------------------------------------------------------------------
PRINT_STRING:
    NOP                                    ; 6926: 00

; Fetch/advance HL; zero returns, CR is processed by CPC newline helper, spaces are skipped before scanning the next word.
PRINT_STRING_NEXT_CHARACTER:
    LD A,(HL)                              ; 6927: 7E
    INC HL                                 ; 6928: 23
    OR A                                   ; 6929: B7
    RET Z                                  ; 692A: C8
    CALL CPC_STRING_NEWLINE                ; 692B: CD 89 9E
    NOP                                    ; 692E: 00
    NOP                                    ; 692F: 00
    JR Z,PRINT_STRING_NEXT_CHARACTER       ; 6930: 28 F5
    CP $20                                 ; 6932: FE 20
    JR Z,PRINT_STRING_NEXT_CHARACTER       ; 6934: 28 F1
    DEC HL                                 ; 6936: 2B
    PUSH HL                                ; 6937: E5
    LD B,$00                               ; 6938: 06 00

; Count word length in B while scanning to space, zero or CR; the saved first-character pointer remains on the stack.
PRINT_STRING_COUNT_WORD:
    LD A,(HL)                              ; 693A: 7E
    CP $20                                 ; 693B: FE 20
    JR Z,PRINT_STRING_PREPARE_WORD         ; 693D: 28 0B
    OR A                                   ; 693F: B7
    JR Z,PRINT_STRING_PREPARE_WORD         ; 6940: 28 08
    CP $0D                                 ; 6942: FE 0D
    JR Z,PRINT_STRING_PREPARE_WORD         ; 6944: 28 04
    INC B                                  ; 6946: 04
    INC HL                                 ; 6947: 23
    JR PRINT_STRING_COUNT_WORD             ; 6948: 18 F0

; Compare legacy remaining-column counter with word length B; the three-byte wrap call is NOPed, so restore first-character HL without enforcing software wrap.
PRINT_STRING_PREPARE_WORD:
    LD A,(CHARS_REMAINING)                 ; 694A: 3A 25 69
    CP B                                   ; 694D: B8
    NOP                                    ; 694E: 00
    NOP                                    ; 694F: 00
    NOP                                    ; 6950: 00
    POP HL                                 ; 6951: E1

; Emit word characters through PUTCH until space, zero or CR; HL then points at that delimiter.
PRINT_STRING_EMIT_WORD:
    LD A,(HL)                              ; 6952: 7E
    CP $20                                 ; 6953: FE 20
    JR Z,PRINT_STRING_FINISH_WORD          ; 6955: 28 0D
    OR A                                   ; 6957: B7
    JR Z,PRINT_STRING_FINISH_WORD          ; 6958: 28 0A
    CP $0D                                 ; 695A: FE 0D
    JR Z,PRINT_STRING_FINISH_WORD          ; 695C: 28 06
    CALL PUTCH                             ; 695E: CD 7E 68
    INC HL                                 ; 6961: 23
    JR PRINT_STRING_EMIT_WORD              ; 6962: 18 EE

; Subtract word length modulo 256. Print a space and decrement the result unless the subtraction is zero, even before CR or the terminator. An exact count suppresses the space and can join adjacent words. Save the result and process the delimiter.
PRINT_STRING_FINISH_WORD:
    LD A,(CHARS_REMAINING)                 ; 6964: 3A 25 69
    SUB B                                  ; 6967: 90
    CALL NZ,PRINT_SPACE                    ; 6968: C4 1C 69
    LD (CHARS_REMAINING),A                 ; 696B: 32 25 69
    JR PRINT_STRING                        ; 696E: 18 B6

; 61 little-endian pointers; ends $69E9 inclusive.
ROOM_POINTERS:
    DW ROOM_AIRCRAFT                    ; 6970: index $00 - AN AIRCRAFT
    DW ROOM_GIANT_FOREST                ; 6972: index $01 - A GIANT FOREST
    DW ROOM_JUNGLE_CLEARING             ; 6974: index $02 - A JUNGLE CLEARING
    DW ROOM_JUNGLE_THICKET              ; 6976: index $03 - A JUNGLE THICKET
    DW ROOM_GRASS_PLAIN                 ; 6978: index $04 - A GRASS PLAIN
    DW ROOM_ERODED_BANK                 ; 697A: index $05 - AN ERODED BANK
    DW ROOM_ROCKY_SLOPE                 ; 697C: index $06 - A ROCKY SLOPE
    DW ROOM_STITCHED_SWAMP              ; 697E: index $07 - A STICHED SWAMP
    DW ROOM_SINKING_SWAMP               ; 6980: index $08 - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_MARSH_LAND                  ; 6982: index $09 - A MARSH LAND
    DW ROOM_SINKING_SWAMP               ; 6984: index $0A - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_SINKING_SWAMP               ; 6986: index $0B - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_SINKING_SWAMP               ; 6988: index $0C - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_SINKING_SWAMP               ; 698A: index $0D - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_SINKING_SWAMP               ; 698C: index $0E - A SINKING SWAMP.YOU ARE SINKING!
    DW ROOM_MINING_GROUND               ; 698E: index $0F - A MINING GROUND. ABOVE 
    DW ROOM_ROCK_TUNNEL                 ; 6990: index $10 - A ROCK TUNNEL
    DW ROOM_AUTOMATIC_TIPPER_TRUCK      ; 6992: index $11 - AN AUTOMATIC TIPPER TRUCK
    DW ROOM_ROCKY_GROUND                ; 6994: index $12 - ROCKY GROUND.THERE IS A ROCK
    DW ROOM_ROCK_CELL                   ; 6996: index $13 - A ROCK CELL
    DW ROOM_LONG_TUNNEL                 ; 6998: index $14 - A LONG TUNNEL
    DW ROOM_MINE_ENTRANCE               ; 699A: index $15 - A MINE ENTRANCE
    DW ROOM_OPEN_CLEARING               ; 699C: index $16 - AN OPEN CLEARING
    DW ROOM_BURNT_BUSHES                ; 699E: index $17 - BURNT BUSHES
    DW ROOM_AIRCRAFT_WRECKAGE           ; 69A0: index $18 - AN AIRCRAFT WRECKAGE
    DW ROOM_GUARDED_CLEARING            ; 69A2: index $19 - A GUARDED CLEARING
    DW ROOM_GUARDS_HUT                  ; 69A4: index $1A - A GUARDS HUT
    DW ROOM_DRIED_RIVER_BED             ; 69A6: index $1B - A DRIED RIVER BED
    DW ROOM_JUNGLE_TRAIL                ; 69A8: index $1C - A JUNGLE TRAIL
    DW ROOM_RIVER_BANK                  ; 69AA: index $1D - A RIVER BANK
    DW ROOM_MOUNTAIN_SHELTER            ; 69AC: index $1E - A MOUNTAIN SHELTER
    DW ROOM_OPEN_SEA_AND_ARE_DRIFTING   ; 69AE: index $1F - OPEN SEA AND ARE DRIFTING
    DW ROOM_LANDING_CLEARING            ; 69B0: index $20 - A LANDING CLEARING
    DW ROOM_ROCKY_PLAIN                 ; 69B2: index $21 - A ROCKY PLAIN
    DW ROOM_CONTROL_HUT                 ; 69B4: index $22 - A CONTROL HUT
    DW ROOM_ROCKY_SLOPE_35              ; 69B6: index $23 - A ROCKY SLOPE
    DW ROOM_GUARDED_RAVINE              ; 69B8: index $24 - A GUARDED RAVINE
    DW ROOM_VOLCANO_TOP                 ; 69BA: index $25 - A VOLCANOE TOP
    DW ROOM_METAL_PLATFORM              ; 69BC: index $26 - A METAL PLATFORM
    DW ROOM_MAIN_CORRIDOR               ; 69BE: index $27 - A MAIN CORRIDOOR
    DW ROOM_WAITING_ROOM                ; 69C0: index $28 - A WAITING ROOM
    DW ROOM_SAFE_ROOM                   ; 69C2: index $29 - A SAFE ROOM
    DW ROOM_OFFICE                      ; 69C4: index $2A - AN OFFICE
    DW ROOM_PICTURE_GALLERY             ; 69C6: index $2B - A PICTURE GALLERY
    DW ROOM_GUARDS_ROOM                 ; 69C8: index $2C - A GUARDS ROOM
    DW ROOM_OPERATING_ROOM              ; 69CA: index $2D - AN OPERATING ROOM
    DW ROOM_HELIPORT                    ; 69CC: index $2E - A HELIPORT.A HELICOPTER IS ABOVE YOU
    DW ROOM_MESS_ROOM                   ; 69CE: index $2F - A MESS ROOM
    DW ROOM_AIR_ABOVE_VOLCANO           ; 69D0: index $30 - AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT
    DW ROOM_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 69D2: index $31 - AIR ABOVE AN ANTI-AIRCRAFT GUN
    DW ROOM_AIR_ABOVE_THE_SEA           ; 69D4: index $32 - AIR ABOVE THE SEA
    DW ROOM_AIR_ABOVE_THE_SEA           ; 69D6: index $33 - AIR ABOVE THE SEA
    DW ROOM_AIR_ABOVE_THE_SEA           ; 69D8: index $34 - AIR ABOVE THE SEA
    DW ROOM_AIRCRAFT_CARRIER            ; 69DA: index $35 - AIRCRAFT CARRIER
    DW ROOM_THICK_CLOUD_AND_ARE_LOST    ; 69DC: index $36 - A THICK CLOUD AND ARE LOST!
    DW ROOM_RIVER_COVE                  ; 69DE: index $37 - A RIVER COVE
    DW ROOM_AIR_ABOVE_THE_LAND          ; 69E0: index $38 - AIR ABOVE THE LAND
    DW ROOM_AIR_ABOVE_THE_LAND          ; 69E2: index $39 - AIR ABOVE THE LAND
    DW ROOM_MID_AIR                     ; 69E4: index $3A - MID AIR
    DW ROOM_PARACHUTE_BUNDLE            ; 69E6: index $3B - A DARK BUNDLE
    DW ROOM_HELICOPTER                  ; 69E8: index $3C - A HELICOPTER

; Room 0 description, AN AIRCRAFT. Exits here are display text, not movement records.
ROOM_AIRCRAFT:
    DB "AN AIRCRAFT",$0D ; 69EA
    DB "THERE ARE NO",$0D ; 69F6
    DB "OBVIOUS EXITS",$0D ; 6A03
    DB $00 ; 6A11

; ROOM record 1; pointer at $6972. A GIANT FOREST / EXITS:NORTH,EAST,WEST / 
ROOM_GIANT_FOREST:
    DB "A GIANT FOREST",$0D ; 6A12
    DB "EXITS:NORTH,EAST,WEST",$0D ; 6A21
    DB $00 ; 6A37

; ROOM record 2; pointer at $6974. A JUNGLE CLEARING / EXITS:SOUTH,WEST / 
ROOM_JUNGLE_CLEARING:
    DB "A JUNGLE CLEARING",$0D ; 6A38
    DB "EXITS:SOUTH,WEST",$0D ; 6A4A
    DB $00 ; 6A5B

; ROOM record 3; pointer at $6976. A JUNGLE THICKET / EXITS:NORTH,SOUTH,EAST / 
ROOM_JUNGLE_THICKET:
    DB "A JUNGLE THICKET",$0D ; 6A5C
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 6A6D
    DB $00 ; 6A84

; ROOM record 4; pointer at $6978. A GRASS PLAIN / EXITS:SOUTH,WEST / 
ROOM_GRASS_PLAIN:
    DB "A GRASS PLAIN",$0D ; 6A85
    DB "EXITS:SOUTH,WEST",$0D ; 6A93
    DB $00 ; 6AA4

; ROOM record 5; pointer at $697A. AN ERODED BANK / EXITS:NORTH,WEST,A CREVASSE TO THE   / SOUTH / 
ROOM_ERODED_BANK:
    DB "AN ERODED BANK",$0D ; 6AA5
    DB "EXITS:NORTH,WEST,A CREVASSE TO THE  ",$0D ; 6AB4
    DB "SOUTH",$0D ; 6AD9
    DB $00 ; 6ADF

; ROOM record 6; pointer at $697C. A ROCKY SLOPE / EXITS:NORTH,EAST / 
ROOM_ROCKY_SLOPE:
    DB "A ROCKY SLOPE",$0D ; 6AE0
    DB "EXITS:NORTH,EAST",$0D ; 6AEE
    DB $00 ; 6AFF

; ROOM record 7; pointer at $697E. A STICHED SWAMP / EXITS:SOUTH,EAST,WEST / 
ROOM_STITCHED_SWAMP:
    DB "A STICHED SWAMP",$0D ; 6B00
    DB "EXITS:SOUTH,EAST,WEST",$0D ; 6B10
    DB $00 ; 6B26

; Shared description for rooms 8, 10, 11, 12, 13 and 14. They have different exits. Moving between them preserves the shared deadline counter. Room 7 or 9 clears it before the next prompt increments it to 1.
ROOM_SINKING_SWAMP:
    DB "A SINKING SWAMP.YOU ARE SINKING!",$0D ; 6B27
    DB "EXITS:NORTH,SOUTH,EAST,WEST",$0D ; 6B48
    DB $00 ; 6B64

; ROOM record 9; pointer at $6982. A MARSH LAND / EXITS:SOUTH,UP / 
ROOM_MARSH_LAND:
    DB "A MARSH LAND",$0D ; 6B65
    DB "EXITS:SOUTH,UP",$0D ; 6B72
    DB $00 ; 6B81

; ROOM record 15; pointer at $698E. A MINING GROUND. ABOVE  / YOU IS A TRUCK / EXITS:UP,DOWN / 
ROOM_MINING_GROUND:
    DB "A MINING GROUND. ABOVE ",$0D ; 6B82
    DB "YOU IS A TRUCK",$0D ; 6B9A
    DB "EXITS:UP,DOWN",$0D ; 6BA9
    DB $00 ; 6BB7

; ROOM record 16; pointer at $6990. A ROCK TUNNEL / EXITS:NORTH,SOUTH,DOWN / 
ROOM_ROCK_TUNNEL:
    DB "A ROCK TUNNEL",$0D ; 6BB8
    DB "EXITS:NORTH,SOUTH,DOWN",$0D ; 6BC6
    DB $00 ; 6BDD

; ROOM record 17; pointer at $6992. AN AUTOMATIC TIPPER TRUCK / EXITS:DOWN / 
ROOM_AUTOMATIC_TIPPER_TRUCK:
    DB "AN AUTOMATIC TIPPER TRUCK",$0D ; 6BDE
    DB "EXITS:DOWN",$0D ; 6BF8
    DB $00 ; 6C03

; ROOM record 18; pointer at $6994. ROCKY GROUND.THERE IS A ROCK / FACE TO THE SOUTH / EXITS:NORTH / 
ROOM_ROCKY_GROUND:
    DB "ROCKY GROUND.THERE IS A ROCK",$0D ; 6C04
    DB "FACE TO THE SOUTH",$0D ; 6C21
    DB "EXITS:NORTH",$0D ; 6C33
    DB $00 ; 6C3F

; ROOM record 19; pointer at $6996. A ROCK CELL / THERE ARE NO EXITS!! / 
ROOM_ROCK_CELL:
    DB "A ROCK CELL",$0D ; 6C40
    DB "THERE ARE NO EXITS!!",$0D ; 6C4C
    DB $00 ; 6C61

; ROOM record 20; pointer at $6998. A LONG TUNNEL / EXITS:NORTH,UP / 
ROOM_LONG_TUNNEL:
    DB "A LONG TUNNEL",$0D ; 6C62
    DB "EXITS:NORTH,UP",$0D ; 6C70
    DB $00 ; 6C7F

; ROOM record 21; pointer at $699A. A MINE ENTRANCE / EXITS:SOUTH,WEST,DOWN / 
ROOM_MINE_ENTRANCE:
    DB "A MINE ENTRANCE",$0D ; 6C80
    DB "EXITS:SOUTH,WEST,DOWN",$0D ; 6C90
    DB $00 ; 6CA6

; ROOM record 22; pointer at $699C. AN OPEN CLEARING / EXITS:EAST,WEST / 
ROOM_OPEN_CLEARING:
    DB "AN OPEN CLEARING",$0D ; 6CA7
    DB "EXITS:EAST,WEST",$0D ; 6CB8
    DB $00 ; 6CC8

; ROOM record 23; pointer at $699E. BURNT BUSHES / EXITS:SOUTH,EAST,WEST / 
ROOM_BURNT_BUSHES:
    DB "BURNT BUSHES",$0D ; 6CC9
    DB "EXITS:SOUTH,EAST,WEST",$0D ; 6CD6
    DB $00 ; 6CEC

; ROOM record 24; pointer at $69A0. AN AIRCRAFT WRECKAGE / THERE IS A DARK CORNER HERE / EXITS:SOUTH,EAST / 
ROOM_AIRCRAFT_WRECKAGE:
    DB "AN AIRCRAFT WRECKAGE",$0D ; 6CED
    DB "THERE IS A DARK CORNER HERE",$0D ; 6D02
    DB "EXITS:SOUTH,EAST",$0D ; 6D1E
    DB $00 ; 6D2F

; ROOM record 25; pointer at $69A2. A GUARDED CLEARING / EXITS:NORTH,SOUTH,EAST / 
ROOM_GUARDED_CLEARING:
    DB "A GUARDED CLEARING",$0D ; 6D30
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 6D43
    DB $00 ; 6D5A

; ROOM record 26; pointer at $69A4. A GUARDS HUT / EXITS:NORTH,SOUTH / THERE IS A TABLE WITH GRAFFITTI ON IT / 
ROOM_GUARDS_HUT:
    DB "A GUARDS HUT",$0D ; 6D5B
    DB "EXITS:NORTH,SOUTH",$0D ; 6D68
    DB "THERE IS A TABLE WITH GRAFFITTI ON IT",$0D ; 6D7A
    DB $00 ; 6DA0

; ROOM record 27; pointer at $69A6. A DRIED RIVER BED / EXITS:NORTH,SOUTH,EAST / 
ROOM_DRIED_RIVER_BED:
    DB "A DRIED RIVER BED",$0D ; 6DA1
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 6DB3
    DB $00 ; 6DCA

; Room 28 (A JUNGLE TRAIL). The MCP alternate route from the burnt bushes reaches the trail and then the dried river bed with two SOUTH commands.
ROOM_JUNGLE_TRAIL:
    DB "A JUNGLE TRAIL",$0D ; 6DCB
    DB "EXITS:NORTH,SOUTH,WEST",$0D ; 6DDA
    DB $00 ; 6DF1

; ROOM record 29; pointer at $69AA. A RIVER BANK / EXITS:EAST / 
ROOM_RIVER_BANK:
    DB "A RIVER BANK",$0D ; 6DF2
    DB "EXITS:EAST",$0D ; 6DFF
    DB $00 ; 6E0A

; ROOM record 30; pointer at $69AC. A MOUNTAIN SHELTER / EXITS:WEST,DOWN / 
ROOM_MOUNTAIN_SHELTER:
    DB "A MOUNTAIN SHELTER",$0D ; 6E0B
    DB "EXITS:WEST,DOWN",$0D ; 6E1E
    DB $00 ; 6E2E

; Room 31 (OPEN SEA AND ARE DRIFTING). No movement or ACT_GOTO targets this ID. The fatal boat answer prints a message and ends the game from river bank room 29.
ROOM_OPEN_SEA_AND_ARE_DRIFTING:
    DB "OPEN SEA AND ARE DRIFTING",$0D ; 6E2F
    DB $00 ; 6E49

; ROOM record 32; pointer at $69B0. A LANDING CLEARING / EXITS:NORTH,WEST / 
ROOM_LANDING_CLEARING:
    DB "A LANDING CLEARING",$0D ; 6E4A
    DB "EXITS:NORTH,WEST",$0D ; 6E5D
    DB $00 ; 6E6E

; Room 33 (A ROCKY PLAIN). MCP verified WEST from the mine entrance and SOUTH onward to the control hut.
ROOM_ROCKY_PLAIN:
    DB "A ROCKY PLAIN",$0D ; 6E6F
    DB "EXITS:SOUTH,EAST",$0D ; 6E7D
    DB $00 ; 6E8E

; ROOM record 34; pointer at $69B4. A CONTROL HUT / EXITS:NORTH,EAST,UP / 
ROOM_CONTROL_HUT:
    DB "A CONTROL HUT",$0D ; 6E8F
    DB "EXITS:NORTH,EAST,UP",$0D ; 6E9D
    DB $00 ; 6EB1

; ROOM record 35; pointer at $69B6. A ROCKY SLOPE / EXITS:SOUTH,DOWN / 
ROOM_ROCKY_SLOPE_35:
    DB "A ROCKY SLOPE",$0D ; 6EB2
    DB "EXITS:SOUTH,DOWN",$0D ; 6EC0
    DB $00 ; 6ED1

; ROOM record 36; pointer at $69B8. A GUARDED RAVINE / EXITS:NORTH,SOUTH / 
ROOM_GUARDED_RAVINE:
    DB "A GUARDED RAVINE",$0D ; 6ED2
    DB "EXITS:NORTH,SOUTH",$0D ; 6EE3
    DB $00 ; 6EF5

; ROOM record 37; pointer at $69BA. A VOLCANOE TOP / EXITS:NORTH,STEPS GOING DOWN / 
ROOM_VOLCANO_TOP:
    DB "A VOLCANOE TOP",$0D ; 6EF6
    DB "EXITS:NORTH,STEPS GOING DOWN",$0D ; 6F05
    DB $00 ; 6F22

; ROOM record 38; pointer at $69BC. A METAL PLATFORM / EXITS:UP / 
ROOM_METAL_PLATFORM:
    DB "A METAL PLATFORM",$0D ; 6F23
    DB "EXITS:UP",$0D ; 6F34
    DB $00 ; 6F3D

; ROOM record 39; pointer at $69BE. A MAIN CORRIDOOR / EXITS:NORTH,SOUTH,EAST / 
ROOM_MAIN_CORRIDOR:
    DB "A MAIN CORRIDOOR",$0D ; 6F3E
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 6F4F
    DB $00 ; 6F66

; ROOM record 40; pointer at $69C0. A WAITING ROOM / EXITS:EAST,WEST,DOWN / 
ROOM_WAITING_ROOM:
    DB "A WAITING ROOM",$0D ; 6F67
    DB "EXITS:EAST,WEST,DOWN",$0D ; 6F76
    DB $00 ; 6F8B

; ROOM record 41; pointer at $69C2. A SAFE ROOM / EXITS:SOUTH,WEST / 
ROOM_SAFE_ROOM:
    DB "A SAFE ROOM",$0D ; 6F8C
    DB "EXITS:SOUTH,WEST",$0D ; 6F98
    DB $00 ; 6FA9

; ROOM record 42; pointer at $69C4. AN OFFICE / EXITS:NORTH,WEST,UP / 
ROOM_OFFICE:
    DB "AN OFFICE",$0D ; 6FAA
    DB "EXITS:NORTH,WEST,UP",$0D ; 6FB4
    DB $00 ; 6FC8

; ROOM record 43; pointer at $69C6. A PICTURE GALLERY / EXITS:NORTH,SOUTH,EAST / 
ROOM_PICTURE_GALLERY:
    DB "A PICTURE GALLERY",$0D ; 6FC9
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 6FDB
    DB $00 ; 6FF2

; ROOM record 44; pointer at $69C8. A GUARDS ROOM / EXITS:NORTH,SOUTH,EAST / 
ROOM_GUARDS_ROOM:
    DB "A GUARDS ROOM",$0D ; 6FF3
    DB "EXITS:NORTH,SOUTH,EAST",$0D ; 7001
    DB $00 ; 7018

; ROOM record 45; pointer at $69CA. AN OPERATING ROOM / EXITS:NORTH,EAST / 
ROOM_OPERATING_ROOM:
    DB "AN OPERATING ROOM",$0D ; 7019
    DB "EXITS:NORTH,EAST",$0D ; 702B
    DB $00 ; 703C

; ROOM record 46; pointer at $69CC. A HELIPORT.A HELICOPTER IS ABOVE YOU / EXITS:NORTH,WEST,UP / 
ROOM_HELIPORT:
    DB "A HELIPORT.A HELICOPTER IS ABOVE YOU",$0D ; 703D
    DB "EXITS:NORTH,WEST,UP",$0D ; 7062
    DB $00 ; 7076

; Room 47 (A MESS ROOM). MCP verified EAST from the guards room and SOUTH onward to the heliport, bypassing the operating room.
ROOM_MESS_ROOM:
    DB "A MESS ROOM",$0D ; 7077
    DB "EXITS:SOUTH,WEST",$0D ; 7083
    DB $00 ; 7094

; ROOM record 48; pointer at $69D0. AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT / GUN IS TO THE SOUTH / EXITS:NORTH,SOUTH,EAST,WEST / 
ROOM_AIR_ABOVE_VOLCANO:
    DB "AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT",$0D ; 7095
    DB "GUN IS TO THE SOUTH",$0D ; 70B9
    DB "EXITS:NORTH,SOUTH,EAST,WEST",$0D ; 70CD
    DB $00 ; 70E9

; ROOM record 49; pointer at $69D2. AIR ABOVE AN ANTI-AIRCRAFT GUN / 
ROOM_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN:
    DB "AIR ABOVE AN ANTI-AIRCRAFT GUN",$0D ; 70EA
    DB $00 ; 7109

; ROOM record 50; pointer at $69D4. AIR ABOVE THE SEA / EXITS:NORTH,SOUTH,EAST,WEST / 
ROOM_AIR_ABOVE_THE_SEA:
    DB "AIR ABOVE THE SEA",$0D ; 710A
    DB "EXITS:NORTH,SOUTH,EAST,WEST",$0D ; 711C
    DB $00 ; 7138

; ROOM record 53; pointer at $69DA. AIRCRAFT CARRIER / 
ROOM_AIRCRAFT_CARRIER:
    DB "AIRCRAFT CARRIER",$0D ; 7139
    DB $00 ; 714A

; ROOM record 54; pointer at $69DC. A THICK CLOUD AND ARE LOST! / 
ROOM_THICK_CLOUD_AND_ARE_LOST:
    DB "A THICK CLOUD AND ARE LOST!",$0D ; 714B
    DB $00 ; 7167

; ROOM record 55; pointer at $69DE. A RIVER COVE / EXITS:NORTH,DOWNSTREAM / 
ROOM_RIVER_COVE:
    DB "A RIVER COVE",$0D ; 7168
    DB "EXITS:NORTH,DOWNSTREAM",$0D ; 7175
    DB $00 ; 718C

; Shared description for two distinct flight rooms, 56 and 57. MCP verified EAST from the volcano and three SOUTH commands through these locations and room 52 to the carrier victory.
ROOM_AIR_ABOVE_THE_LAND:
    DB "AIR ABOVE THE LAND",$0D ; 718D
    DB "EXITS:NORTH,SOUTH,EAST,WEST",$0D ; 71A0
    DB $00 ; 71BC

; Room 58. Reached by PULL LEVER with PARACHUTE_EXIT_SAFE set; observed in MCP play.
ROOM_MID_AIR:
    DB "MID AIR",$0D ; 71BD
    DB $00 ; 71C5

; Room 59, A DARK BUNDLE; PULL CORD moves here, REMOVE PARACHUTE reaches room 2. MCP verified.
ROOM_PARACHUTE_BUNDLE:
    DB "A DARK BUNDLE",$0D ; 71C6
    DB $00 ; 71D4

; ROOM record 60; pointer at $69E8. A HELICOPTER / EXITS:DOWN / 
ROOM_HELICOPTER:
    DB "A HELICOPTER",$0D ; 71D5
    DB "EXITS:DOWN",$0D ; 71E2
    DB $00 ; 71ED

; 49 little-endian pointers, IDs 0..48; ends $724F inclusive.
OBJECT_POINTERS:
    DW OBJECT_TEXT                      ; 71EE: index $00
    DW OBJECT_PACKED_PARACHUTE          ; 71F0: index $01
    DW OBJECT_AIRCRAFT_LEVER            ; 71F2: index $02
    DW OBJECT_MATCH                     ; 71F4: index $03
    DW OBJECT_BRANCH                    ; 71F6: index $04
    DW OBJECT_GUARD                     ; 71F8: index $05
    DW OBJECT_BOAT                      ; 71FA: index $06
    DW OBJECT_ROPE                      ; 71FC: index $07
    DW OBJECT_NATIVE_WOMAN              ; 71FE: index $08
    DW OBJECT_PLASTIC_EXPLOSIVE         ; 7200: index $09
    DW OBJECT_STARTER_BUTTON            ; 7202: index $0A
    DW OBJECT_PEDAL                     ; 7204: index $0B
    DW OBJECT_CONTROL_SWITCH            ; 7206: index $0C
    DW OBJECT_CONTROL_SWITCH            ; 7208: index $0D
    DW OBJECT_LANDING_LIGHT_ON          ; 720A: index $0E
    DW OBJECT_LANDING_LIGHT_OFF         ; 720C: index $0F
    DW OBJECT_LUCKY_BEADS               ; 720E: index $10
    DW OBJECT_TANK                      ; 7210: index $11
    DW OBJECT_SMALL_HOLE_IN_PANEL       ; 7212: index $12
    DW OBJECT_PEN_LIGHT_TORCH           ; 7214: index $13
    DW OBJECT_GUN                       ; 7216: index $14
    DW OBJECT_KNIFE                     ; 7218: index $15
    DW OBJECT_ROPE_ATTACHED_TO_A_ROCK   ; 721A: index $16
    DW OBJECT_BRIEFCASE                 ; 721C: index $17
    DW OBJECT_SECRET_PLANS              ; 721E: index $18
    DW OBJECT_FOUR_NUMBER_SAFE          ; 7220: index $19
    DW OBJECT_COLONEL_WORKING           ; 7222: index $1A
    DW OBJECT_GUARD_27                  ; 7224: index $1B
    DW OBJECT_FLIGHT_OPERATOR           ; 7226: index $1C
    DW OBJECT_CUPBOARD                  ; 7228: index $1D
    DW OBJECT_DEAD_FLIGHT_OPERATOR      ; 722A: index $1E
    DW OBJECT_SIGN                      ; 722C: index $1F
    DW OBJECT_OPEN_SAFE                 ; 722E: index $20
    DW OBJECT_OPEN_PARACHUTE            ; 7230: index $21
    DW OBJECT_STICK_MAKING_A_BRIDGE     ; 7232: index $22
    DW OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP ; 7234: index $23
    DW OBJECT_ROPE_ATTACHED_TO_TRUCK    ; 7236: index $24
    DW OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK ; 7238: index $25
    DW OBJECT_LANDING_LIGHT_ATTACHMENT  ; 723A: index $26
    DW OBJECT_LANDING_LIGHT_ATTACHMENT  ; 723C: index $27
    DW OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT ; 723E: index $28
    DW OBJECT_DOOR_TO_SOUTH             ; 7240: index $29
    DW OBJECT_STARTING_LEVER            ; 7242: index $2A
    DW OBJECT_DEAD_GUARD                ; 7244: index $2B
    DW OBJECT_DEAD_GUARD                ; 7246: index $2C
    DW OBJECT_DEAD_COLONEL              ; 7248: index $2D
    DW OBJECT_OPEN_BRIEFCASE            ; 724A: index $2E
    DW OBJECT_OPEN_CUPBOARD             ; 724C: index $2F
    DW OBJECT_COLONELS_JACKET           ; 724E: index $30

; Object description strings; object 0 is empty.
OBJECT_TEXT:
    DB $00 ; 7250

; Object 1, A PARACHUTE WITH A CORD; locations $FE held, $FD worn, $FC after pulling cord, observed in MCP play. Description for object ID(s) 1: A PARACHUTE WITH A CORD. Location transitions observed at steps 1,2,4,18,19,21.
OBJECT_PACKED_PARACHUTE:
    DB "A PARACHUTE WITH A CORD",$00 ; 7251

; Object 2, A DOOR LEVER; parser noun token $24. Both object IDs and word tokens are separate namespaces.
OBJECT_AIRCRAFT_LEVER:
    DB "A DOOR LEVER",$00 ; 7269

; OBJECT record 3; pointer at $71F4. A MATCH
OBJECT_MATCH:
    DB "A MATCH",$00 ; 7276

; Description for object ID(s) 4: A BRANCH. Location transitions observed at steps 8,25,56.
OBJECT_BRANCH:
    DB "A BRANCH",$00 ; 727E

; Description for object ID(s) 5: A GUARD. Location transitions observed at steps 40.
OBJECT_GUARD:
    DB "A GUARD",$00 ; 7287

; Description for object ID(s) 6: A BOAT. Location transitions observed at steps 48.
OBJECT_BOAT:
    DB "A BOAT",$00 ; 728F

; Description for object ID(s) 7: A ROPE. Location transitions observed at steps 50,65.
OBJECT_ROPE:
    DB "A ROPE",$00 ; 7296

; Description for object ID(s) 8: A NATIVE WOMAN. Location transitions observed at steps 16,33.
OBJECT_NATIVE_WOMAN:
    DB "A NATIVE WOMAN",$00 ; 729D

; Description for object ID(s) 9: SOME PLASTIC EXPLOSIVE. Location transitions observed at steps 73,82.
OBJECT_PLASTIC_EXPLOSIVE:
    DB "SOME PLASTIC EXPLOSIVE",$00 ; 72AC

; OBJECT record 10; pointer at $7202. A STARTER BUTTON
OBJECT_STARTER_BUTTON:
    DB "A STARTER BUTTON",$00 ; 72C3

; OBJECT record 11; pointer at $7204. A PEDAL
OBJECT_PEDAL:
    DB "A PEDAL",$00 ; 72D4

; Description for object ID(s) 12,13: A CONTROL SWITCH. Location transitions observed at steps 78.
OBJECT_CONTROL_SWITCH:
    DB "A CONTROL SWITCH",$00 ; 72DC

; Description for object ID(s) 14: A LANDING LIGHT ON. Location transitions observed at steps 78.
OBJECT_LANDING_LIGHT_ON:
    DB "A LANDING LIGHT ON",$00 ; 72ED

; Description for object ID(s) 15: A LANDING LIGHT OFF. Location transitions observed at steps 78,80.
OBJECT_LANDING_LIGHT_OFF:
    DB "A LANDING LIGHT OFF",$00 ; 7300

; Description for object ID(s) 16: SOME LUCKY BEADS. Location transitions observed at steps 10,11,16,27,28,33.
OBJECT_LUCKY_BEADS:
    DB "SOME LUCKY BEADS",$00 ; 7314

; Description for object ID(s) 17: A TANK. Location transitions observed at steps 84.
OBJECT_TANK:
    DB "A TANK",$00 ; 7325

; OBJECT record 18; pointer at $7212. A SMALL HOLE IN PANEL
OBJECT_SMALL_HOLE_IN_PANEL:
    DB "A SMALL HOLE IN PANEL",$00 ; 732C

; Description for object ID(s) 19: A PEN LIGHT TORCH. Location transitions observed at steps 40,42.
OBJECT_PEN_LIGHT_TORCH:
    DB "A PEN LIGHT TORCH",$00 ; 7342

; Description for object ID(s) 20: A GUN. Location transitions observed at steps 40,41.
OBJECT_GUN:
    DB "A GUN",$00 ; 7354

; Description for object ID(s) 21: A KNIFE. Location transitions observed at steps 16,17,33,34.
OBJECT_KNIFE:
    DB "A KNIFE",$00 ; 735A

; Description for object ID(s) 22: A ROPE ATTACHED TO A ROCK. Location transitions observed at steps 65,67.
OBJECT_ROPE_ATTACHED_TO_A_ROCK:
    DB "A ROPE ATTACHED TO A ROCK",$00 ; 7362

; Description for object ID(s) 23: A BRIEFCASE. Location transitions observed at steps 95,96.
OBJECT_BRIEFCASE:
    DB "A BRIEFCASE",$00 ; 737C

; OBJECT record 24; pointer at $721E. SOME SECRET PLANS
OBJECT_SECRET_PLANS:
    DB "SOME SECRET PLANS",$00 ; 7388

; Description for object ID(s) 25: A FOUR NUMBER SAFE. Location transitions observed at steps 95.
OBJECT_FOUR_NUMBER_SAFE:
    DB "A FOUR NUMBER SAFE",$00 ; 739A

; Description for object ID(s) 26: A COLONEL WORKING. Location transitions observed at steps 98.
OBJECT_COLONEL_WORKING:
    DB "A COLONEL WORKING",$00 ; 73AD

; OBJECT record 27; pointer at $7224. A GUARD
OBJECT_GUARD_27:
    DB "A GUARD",$00 ; 73BF

; OBJECT record 28; pointer at $7226. A FLIGHT OPERATOR
OBJECT_FLIGHT_OPERATOR:
    DB "A FLIGHT OPERATOR",$00 ; 73C7

; Description for object ID(s) 29: A CUPBOARD. Location transitions observed at steps 99.
OBJECT_CUPBOARD:
    DB "A CUPBOARD",$00 ; 73D9

; OBJECT record 30; pointer at $722A. A DEAD FLIGHT OPERATOR
OBJECT_DEAD_FLIGHT_OPERATOR:
    DB "A DEAD FLIGHT OPERATOR",$00 ; 73E4

; OBJECT record 31; pointer at $722C. A SIGN
OBJECT_SIGN:
    DB "A SIGN",$00 ; 73FB

; Description for object ID(s) 32: AN OPEN SAFE. Location transitions observed at steps 95.
OBJECT_OPEN_SAFE:
    DB "AN OPEN SAFE",$00 ; 7402

; Object 33, AN OPENED PARACHUTE. PULL CORD creates it in room 58 before moving player to room 59; location $3A observed in MCP RAM. Description for object ID(s) 33: AN OPENED PARACHUTE. Location transitions observed at steps 4,21.
OBJECT_OPEN_PARACHUTE:
    DB "AN OPENED PARACHUTE",$00 ; 740F

; Description for object ID(s) 34: A STICK MAKING A BRIDGE. Location transitions observed at steps 56.
OBJECT_STICK_MAKING_A_BRIDGE:
    DB "A STICK MAKING A BRIDGE",$00 ; 7423

; Description for object ID(s) 35: A LARGE ROCK WITH AN INSET GRIP. Location transitions observed at steps 65.
OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP:
    DB "A LARGE ROCK WITH AN INSET GRIP",$00 ; 743B

; OBJECT record 36; pointer at $7236. A ROPE ATTACHED TO TRUCK
OBJECT_ROPE_ATTACHED_TO_TRUCK:
    DB "A ROPE ATTACHED TO TRUCK",$00 ; 745B

; Description for object ID(s) 37: A ROPE ATTACHED TO TRUCK AND    / ROCK. Location transitions observed at steps 67.
OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK:
    DB "A ROPE ATTACHED TO TRUCK AND   ",$0D ; 7474
    DB "ROCK",$00 ; 7494

; Description for object ID(s) 39: A LANDING LIGHT ATTACHMENT. Location transitions observed at steps 80,82.
OBJECT_LANDING_LIGHT_ATTACHMENT:
    DB "A LANDING LIGHT ATTACHMENT",$00 ; 7499

; Description for object ID(s) 40: A LANDING LIGHT WITH DYNAMITE IN IT. Location transitions observed at steps 82,84.
OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT:
    DB "A LANDING LIGHT WITH DYNAMITE IN IT",$00 ; 74B4

; Description for object ID(s) 41: A DOOR TO SOUTH. Location transitions observed at steps 90.
OBJECT_DOOR_TO_SOUTH:
    DB "A DOOR TO SOUTH",$00 ; 74D8

; OBJECT record 42; pointer at $7242. A STARTING LEVER
OBJECT_STARTING_LEVER:
    DB "A STARTING LEVER",$00 ; 74E8

; Description for object ID(s) 43: A DEAD GUARD. Location transitions observed at steps 40.
OBJECT_DEAD_GUARD:
    DB "A DEAD GUARD",$00 ; 74F9

; Description for object ID(s) 45: A DEAD COLONEL. Location transitions observed at steps 98.
OBJECT_DEAD_COLONEL:
    DB "A DEAD COLONEL",$00 ; 7506

; OBJECT record 46; pointer at $724A. AN OPEN BRIEFCASE
OBJECT_OPEN_BRIEFCASE:
    DB "AN OPEN BRIEFCASE",$00 ; 7515

; Description for object ID(s) 47: AN OPEN CUPBOARD. Location transitions observed at steps 99.
OBJECT_OPEN_CUPBOARD:
    DB "AN OPEN CUPBOARD",$00 ; 7527

; Description for object ID(s) 48: A COLONELS JACKET. Location transitions observed at steps 99,100,101,107.
OBJECT_COLONELS_JACKET:
    DB "A COLONELS JACKET",$00 ; 7538

; 49 initial location bytes, indexed by object ID 0..48, then $FF. Comments give decimal IDs (hex in parentheses), OBJECT_* description labels and location meanings. $FC=nonexistent, $FD=worn, $FE=held. Distinct IDs may share a description pointer; they still have separate location bytes.
INITIAL_ITEM_ROOMS:
    DB $FC ; 754A: object 00 ($00) OBJECT_TEXT -> nonexistent
    DB $00 ; 754B: object 01 ($01) OBJECT_PACKED_PARACHUTE -> room 0 ($00): AN AIRCRAFT
    DB $00 ; 754C: object 02 ($02) OBJECT_AIRCRAFT_LEVER -> room 0 ($00): AN AIRCRAFT
    DB $03 ; 754D: object 03 ($03) OBJECT_MATCH -> room 3 ($03): A JUNGLE THICKET
    DB $18 ; 754E: object 04 ($04) OBJECT_BRANCH -> room 24 ($18): AN AIRCRAFT WRECKAGE
    DB $19 ; 754F: object 05 ($05) OBJECT_GUARD -> room 25 ($19): A GUARDED CLEARING
    DB $37 ; 7550: object 06 ($06) OBJECT_BOAT -> room 55 ($37): A RIVER COVE
    DB $1E ; 7551: object 07 ($07) OBJECT_ROPE -> room 30 ($1E): A MOUNTAIN SHELTER
    DB $04 ; 7552: object 08 ($08) OBJECT_NATIVE_WOMAN -> room 4 ($04): A GRASS PLAIN
    DB $10 ; 7553: object 09 ($09) OBJECT_PLASTIC_EXPLOSIVE -> room 16 ($10): A ROCK TUNNEL
    DB $11 ; 7554: object 10 ($0A) OBJECT_STARTER_BUTTON -> room 17 ($11): AN AUTOMATIC TIPPER TRUCK
    DB $11 ; 7555: object 11 ($0B) OBJECT_PEDAL -> room 17 ($11): AN AUTOMATIC TIPPER TRUCK
    DB $22 ; 7556: object 12 ($0C) OBJECT_CONTROL_SWITCH -> room 34 ($22): A CONTROL HUT; shared description for IDs 12, 13
    DB $FC ; 7557: object 13 ($0D) OBJECT_CONTROL_SWITCH -> nonexistent; shared description for IDs 12, 13
    DB $20 ; 7558: object 14 ($0E) OBJECT_LANDING_LIGHT_ON -> room 32 ($20): A LANDING CLEARING
    DB $FC ; 7559: object 15 ($0F) OBJECT_LANDING_LIGHT_OFF -> nonexistent
    DB $FC ; 755A: object 16 ($10) OBJECT_LUCKY_BEADS -> nonexistent
    DB $24 ; 755B: object 17 ($11) OBJECT_TANK -> room 36 ($24): A GUARDED RAVINE
    DB $26 ; 755C: object 18 ($12) OBJECT_SMALL_HOLE_IN_PANEL -> room 38 ($26): A METAL PLATFORM
    DB $FC ; 755D: object 19 ($13) OBJECT_PEN_LIGHT_TORCH -> nonexistent
    DB $FC ; 755E: object 20 ($14) OBJECT_GUN -> nonexistent
    DB $FC ; 755F: object 21 ($15) OBJECT_KNIFE -> nonexistent
    DB $FC ; 7560: object 22 ($16) OBJECT_ROPE_ATTACHED_TO_A_ROCK -> nonexistent
    DB $FC ; 7561: object 23 ($17) OBJECT_BRIEFCASE -> nonexistent
    DB $FC ; 7562: object 24 ($18) OBJECT_SECRET_PLANS -> nonexistent
    DB $29 ; 7563: object 25 ($19) OBJECT_FOUR_NUMBER_SAFE -> room 41 ($29): A SAFE ROOM
    DB $2A ; 7564: object 26 ($1A) OBJECT_COLONEL_WORKING -> room 42 ($2A): AN OFFICE
    DB $2C ; 7565: object 27 ($1B) OBJECT_GUARD_27 -> room 44 ($2C): A GUARDS ROOM
    DB $2D ; 7566: object 28 ($1C) OBJECT_FLIGHT_OPERATOR -> room 45 ($2D): AN OPERATING ROOM
    DB $2A ; 7567: object 29 ($1D) OBJECT_CUPBOARD -> room 42 ($2A): AN OFFICE
    DB $FC ; 7568: object 30 ($1E) OBJECT_DEAD_FLIGHT_OPERATOR -> nonexistent
    DB $10 ; 7569: object 31 ($1F) OBJECT_SIGN -> room 16 ($10): A ROCK TUNNEL
    DB $FC ; 756A: object 32 ($20) OBJECT_OPEN_SAFE -> nonexistent
    DB $FC ; 756B: object 33 ($21) OBJECT_OPEN_PARACHUTE -> nonexistent
    DB $FC ; 756C: object 34 ($22) OBJECT_STICK_MAKING_A_BRIDGE -> nonexistent
    DB $0F ; 756D: object 35 ($23) OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP -> room 15 ($0F): A MINING GROUND. ABOVE 
    DB $FC ; 756E: object 36 ($24) OBJECT_ROPE_ATTACHED_TO_TRUCK -> nonexistent
    DB $FC ; 756F: object 37 ($25) OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK -> nonexistent
    DB $FC ; 7570: object 38 ($26) OBJECT_LANDING_LIGHT_ATTACHMENT -> nonexistent; shared description for IDs 38, 39
    DB $FC ; 7571: object 39 ($27) OBJECT_LANDING_LIGHT_ATTACHMENT -> nonexistent; shared description for IDs 38, 39
    DB $FC ; 7572: object 40 ($28) OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT -> nonexistent
    DB $FC ; 7573: object 41 ($29) OBJECT_DOOR_TO_SOUTH -> nonexistent
    DB $3C ; 7574: object 42 ($2A) OBJECT_STARTING_LEVER -> room 60 ($3C): A HELICOPTER
    DB $FC ; 7575: object 43 ($2B) OBJECT_DEAD_GUARD -> nonexistent; shared description for IDs 43, 44
    DB $FC ; 7576: object 44 ($2C) OBJECT_DEAD_GUARD -> nonexistent; shared description for IDs 43, 44
    DB $FC ; 7577: object 45 ($2D) OBJECT_DEAD_COLONEL -> nonexistent
    DB $FC ; 7578: object 46 ($2E) OBJECT_OPEN_BRIEFCASE -> nonexistent
    DB $FC ; 7579: object 47 ($2F) OBJECT_OPEN_CUPBOARD -> nonexistent
    DB $FC ; 757A: object 48 ($30) OBJECT_COLONELS_JACKET -> nonexistent
    DB $FF ; 757B: end of object locations

; Working location bytes for object IDs 0..48, then $FF; $757C..$75AD inclusive. Same comment format and location codes as INITIAL_ITEM_ROOMS. These captured working values match the initial table; they do not represent the emulator's later walkthrough state.
ITEM_ROOMS:
    DB $FC ; 757C: object 00 ($00) OBJECT_TEXT -> nonexistent
    DB $00 ; 757D: object 01 ($01) OBJECT_PACKED_PARACHUTE -> room 0 ($00): AN AIRCRAFT
    DB $00 ; 757E: object 02 ($02) OBJECT_AIRCRAFT_LEVER -> room 0 ($00): AN AIRCRAFT
    DB $03 ; 757F: object 03 ($03) OBJECT_MATCH -> room 3 ($03): A JUNGLE THICKET
    DB $18 ; 7580: object 04 ($04) OBJECT_BRANCH -> room 24 ($18): AN AIRCRAFT WRECKAGE
    DB $19 ; 7581: object 05 ($05) OBJECT_GUARD -> room 25 ($19): A GUARDED CLEARING
    DB $37 ; 7582: object 06 ($06) OBJECT_BOAT -> room 55 ($37): A RIVER COVE
    DB $1E ; 7583: object 07 ($07) OBJECT_ROPE -> room 30 ($1E): A MOUNTAIN SHELTER
    DB $04 ; 7584: object 08 ($08) OBJECT_NATIVE_WOMAN -> room 4 ($04): A GRASS PLAIN
    DB $10 ; 7585: object 09 ($09) OBJECT_PLASTIC_EXPLOSIVE -> room 16 ($10): A ROCK TUNNEL
    DB $11 ; 7586: object 10 ($0A) OBJECT_STARTER_BUTTON -> room 17 ($11): AN AUTOMATIC TIPPER TRUCK
    DB $11 ; 7587: object 11 ($0B) OBJECT_PEDAL -> room 17 ($11): AN AUTOMATIC TIPPER TRUCK
    DB $22 ; 7588: object 12 ($0C) OBJECT_CONTROL_SWITCH -> room 34 ($22): A CONTROL HUT; shared description for IDs 12, 13
    DB $FC ; 7589: object 13 ($0D) OBJECT_CONTROL_SWITCH -> nonexistent; shared description for IDs 12, 13
    DB $20 ; 758A: object 14 ($0E) OBJECT_LANDING_LIGHT_ON -> room 32 ($20): A LANDING CLEARING
    DB $FC ; 758B: object 15 ($0F) OBJECT_LANDING_LIGHT_OFF -> nonexistent
    DB $FC ; 758C: object 16 ($10) OBJECT_LUCKY_BEADS -> nonexistent
    DB $24 ; 758D: object 17 ($11) OBJECT_TANK -> room 36 ($24): A GUARDED RAVINE
    DB $26 ; 758E: object 18 ($12) OBJECT_SMALL_HOLE_IN_PANEL -> room 38 ($26): A METAL PLATFORM
    DB $FC ; 758F: object 19 ($13) OBJECT_PEN_LIGHT_TORCH -> nonexistent
    DB $FC ; 7590: object 20 ($14) OBJECT_GUN -> nonexistent
    DB $FC ; 7591: object 21 ($15) OBJECT_KNIFE -> nonexistent
    DB $FC ; 7592: object 22 ($16) OBJECT_ROPE_ATTACHED_TO_A_ROCK -> nonexistent
    DB $FC ; 7593: object 23 ($17) OBJECT_BRIEFCASE -> nonexistent
    DB $FC ; 7594: object 24 ($18) OBJECT_SECRET_PLANS -> nonexistent
    DB $29 ; 7595: object 25 ($19) OBJECT_FOUR_NUMBER_SAFE -> room 41 ($29): A SAFE ROOM
    DB $2A ; 7596: object 26 ($1A) OBJECT_COLONEL_WORKING -> room 42 ($2A): AN OFFICE
    DB $2C ; 7597: object 27 ($1B) OBJECT_GUARD_27 -> room 44 ($2C): A GUARDS ROOM
    DB $2D ; 7598: object 28 ($1C) OBJECT_FLIGHT_OPERATOR -> room 45 ($2D): AN OPERATING ROOM
    DB $2A ; 7599: object 29 ($1D) OBJECT_CUPBOARD -> room 42 ($2A): AN OFFICE
    DB $FC ; 759A: object 30 ($1E) OBJECT_DEAD_FLIGHT_OPERATOR -> nonexistent
    DB $10 ; 759B: object 31 ($1F) OBJECT_SIGN -> room 16 ($10): A ROCK TUNNEL
    DB $FC ; 759C: object 32 ($20) OBJECT_OPEN_SAFE -> nonexistent
    DB $FC ; 759D: object 33 ($21) OBJECT_OPEN_PARACHUTE -> nonexistent
    DB $FC ; 759E: object 34 ($22) OBJECT_STICK_MAKING_A_BRIDGE -> nonexistent
    DB $0F ; 759F: object 35 ($23) OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP -> room 15 ($0F): A MINING GROUND. ABOVE 
    DB $FC ; 75A0: object 36 ($24) OBJECT_ROPE_ATTACHED_TO_TRUCK -> nonexistent
    DB $FC ; 75A1: object 37 ($25) OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK -> nonexistent
    DB $FC ; 75A2: object 38 ($26) OBJECT_LANDING_LIGHT_ATTACHMENT -> nonexistent; shared description for IDs 38, 39
    DB $FC ; 75A3: object 39 ($27) OBJECT_LANDING_LIGHT_ATTACHMENT -> nonexistent; shared description for IDs 38, 39
    DB $FC ; 75A4: object 40 ($28) OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT -> nonexistent
    DB $FC ; 75A5: object 41 ($29) OBJECT_DOOR_TO_SOUTH -> nonexistent
    DB $3C ; 75A6: object 42 ($2A) OBJECT_STARTING_LEVER -> room 60 ($3C): A HELICOPTER
    DB $FC ; 75A7: object 43 ($2B) OBJECT_DEAD_GUARD -> nonexistent; shared description for IDs 43, 44
    DB $FC ; 75A8: object 44 ($2C) OBJECT_DEAD_GUARD -> nonexistent; shared description for IDs 43, 44
    DB $FC ; 75A9: object 45 ($2D) OBJECT_DEAD_COLONEL -> nonexistent
    DB $FC ; 75AA: object 46 ($2E) OBJECT_OPEN_BRIEFCASE -> nonexistent
    DB $FC ; 75AB: object 47 ($2F) OBJECT_OPEN_CUPBOARD -> nonexistent
    DB $FC ; 75AC: object 48 ($30) OBJECT_COLONELS_JACKET -> nonexistent
    DB $FF ; 75AD: end of object locations

; 61 little-endian room movement-list pointers, $75AE..$7627.
MOVEMENT_POINTERS:
    DW MOVEMENT_DATA                    ; 75AE: index $00 - AN AIRCRAFT
    DW MOVE_GIANT_FOREST                ; 75B0: index $01 - A GIANT FOREST
    DW MOVE_JUNGLE_CLEARING             ; 75B2: index $02 - A JUNGLE CLEARING
    DW MOVE_JUNGLE_THICKET              ; 75B4: index $03 - A JUNGLE THICKET
    DW MOVE_GRASS_PLAIN                 ; 75B6: index $04 - A GRASS PLAIN
    DW MOVE_ERODED_BANK                 ; 75B8: index $05 - AN ERODED BANK
    DW MOVE_ROCKY_SLOPE                 ; 75BA: index $06 - A ROCKY SLOPE
    DW MOVE_STITCHED_SWAMP              ; 75BC: index $07 - A STICHED SWAMP
    DW MOVE_SINKING_SWAMP_08            ; 75BE: index $08 - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_MARSH_LAND                  ; 75C0: index $09 - A MARSH LAND
    DW MOVE_SINKING_SWAMP_10            ; 75C2: index $0A - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_SINKING_SWAMP_11            ; 75C4: index $0B - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_SINKING_SWAMP_12            ; 75C6: index $0C - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_SINKING_SWAMP_13            ; 75C8: index $0D - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_SINKING_SWAMP_14            ; 75CA: index $0E - A SINKING SWAMP.YOU ARE SINKING!
    DW MOVE_MINING_GROUND               ; 75CC: index $0F - A MINING GROUND. ABOVE 
    DW MOVE_ROCK_TUNNEL                 ; 75CE: index $10 - A ROCK TUNNEL
    DW MOVE_AUTOMATIC_TIPPER_TRUCK      ; 75D0: index $11 - AN AUTOMATIC TIPPER TRUCK
    DW MOVE_ROCKY_GROUND                ; 75D2: index $12 - ROCKY GROUND.THERE IS A ROCK
    DW MOVE_ROCK_CELL                   ; 75D4: index $13 - A ROCK CELL
    DW MOVE_LONG_TUNNEL                 ; 75D6: index $14 - A LONG TUNNEL
    DW MOVE_MINE_ENTRANCE               ; 75D8: index $15 - A MINE ENTRANCE
    DW MOVE_OPEN_CLEARING               ; 75DA: index $16 - AN OPEN CLEARING
    DW MOVE_BURNT_BUSHES                ; 75DC: index $17 - BURNT BUSHES
    DW MOVE_AIRCRAFT_WRECKAGE           ; 75DE: index $18 - AN AIRCRAFT WRECKAGE
    DW MOVE_GUARDED_CLEARING            ; 75E0: index $19 - A GUARDED CLEARING
    DW MOVE_GUARDS_HUT                  ; 75E2: index $1A - A GUARDS HUT
    DW MOVE_DRIED_RIVER_BED             ; 75E4: index $1B - A DRIED RIVER BED
    DW MOVE_JUNGLE_TRAIL                ; 75E6: index $1C - A JUNGLE TRAIL
    DW MOVE_RIVER_BANK                  ; 75E8: index $1D - A RIVER BANK
    DW MOVE_MOUNTAIN_SHELTER            ; 75EA: index $1E - A MOUNTAIN SHELTER
    DW MOVE_OPEN_SEA_AND_ARE_DRIFTING   ; 75EC: index $1F - OPEN SEA AND ARE DRIFTING
    DW MOVE_LANDING_CLEARING            ; 75EE: index $20 - A LANDING CLEARING
    DW MOVE_ROCKY_PLAIN                 ; 75F0: index $21 - A ROCKY PLAIN
    DW MOVE_CONTROL_HUT                 ; 75F2: index $22 - A CONTROL HUT
    DW MOVE_ROCKY_SLOPE_35              ; 75F4: index $23 - A ROCKY SLOPE
    DW MOVE_GUARDED_RAVINE              ; 75F6: index $24 - A GUARDED RAVINE
    DW MOVE_VOLCANO_TOP                 ; 75F8: index $25 - A VOLCANOE TOP
    DW MOVE_METAL_PLATFORM              ; 75FA: index $26 - A METAL PLATFORM
    DW MOVE_MAIN_CORRIDOR               ; 75FC: index $27 - A MAIN CORRIDOOR
    DW MOVE_WAITING_ROOM                ; 75FE: index $28 - A WAITING ROOM
    DW MOVE_SAFE_ROOM                   ; 7600: index $29 - A SAFE ROOM
    DW MOVE_OFFICE                      ; 7602: index $2A - AN OFFICE
    DW MOVE_PICTURE_GALLERY             ; 7604: index $2B - A PICTURE GALLERY
    DW MOVE_GUARDS_ROOM                 ; 7606: index $2C - A GUARDS ROOM
    DW MOVE_OPERATING_ROOM              ; 7608: index $2D - AN OPERATING ROOM
    DW MOVE_HELIPORT                    ; 760A: index $2E - A HELIPORT.A HELICOPTER IS ABOVE YOU
    DW MOVE_MESS_ROOM                   ; 760C: index $2F - A MESS ROOM
    DW MOVE_AIR_ABOVE_VOLCANO           ; 760E: index $30 - AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT
    DW MOVE_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 7610: index $31 - AIR ABOVE AN ANTI-AIRCRAFT GUN
    DW MOVE_AIR_ABOVE_THE_SEA_50        ; 7612: index $32 - AIR ABOVE THE SEA
    DW MOVE_AIR_ABOVE_THE_SEA_51        ; 7614: index $33 - AIR ABOVE THE SEA
    DW MOVE_AIR_ABOVE_THE_SEA_52        ; 7616: index $34 - AIR ABOVE THE SEA
    DW MOVE_AIRCRAFT_CARRIER            ; 7618: index $35 - AIRCRAFT CARRIER
    DW MOVE_THICK_CLOUD_AND_ARE_LOST    ; 761A: index $36 - A THICK CLOUD AND ARE LOST!
    DW MOVE_RIVER_COVE                  ; 761C: index $37 - A RIVER COVE
    DW MOVE_AIR_ABOVE_THE_LAND_56       ; 761E: index $38 - AIR ABOVE THE LAND
    DW MOVE_AIR_ABOVE_THE_LAND_57       ; 7620: index $39 - AIR ABOVE THE LAND
    DW MOVE_MID_AIR                     ; 7622: index $3A - MID AIR
    DW MOVE_PARACHUTE_BUNDLE            ; 7624: index $3B - A DARK BUNDLE
    DW MOVE_HELICOPTER                  ; 7626: index $3C - A HELICOPTER

; ------------------------------------------------------------------------
; MOVEMENT_DATA - Normal exits from each room.
;
; MOVEMENT_POINTERS[current room] selects a list of byte pairs.
; Each pair is DB direction, destination: two separate bytes, not a word.
; First byte: command direction token (DIR_UP=1, DIR_DOWN=2,
; DIR_NORTH=3, DIR_SOUTH=4, DIR_EAST=5, DIR_WEST=6).
; Second byte: destination room NUMBER, expressed as ROOM_ID_*.
; ROOM_ID_* constants are not addresses of room-description strings.
;
; MOVEMENT_END ($FF) appears in the direction position and has no
; destination byte. A list containing only MOVEMENT_END has no normal exits.
; The first list is for room 0 (aircraft), which has no normal exits.
; On a direction match, the engine stores the destination in CURRENT_ROOM
; and returns to MAIN. Otherwise it tries the next pair. Reaching the end
; falls back to command rules, which may provide conditional/special exits.
;
; Example: DB DIR_NORTH,ROOM_ID_JUNGLE_THICKET means NORTH -> room 3.
; ------------------------------------------------------------------------
MOVEMENT_DATA:
    DB MOVEMENT_END ; 7628: no more direction/destination pairs

; Normal exits for room 1: A GIANT FOREST.
MOVE_GIANT_FOREST:
    DB DIR_NORTH,ROOM_ID_JUNGLE_THICKET ; 7629: NORTH -> room 3 (A JUNGLE THICKET)
    DB DIR_EAST,ROOM_ID_ERODED_BANK ; 762B: EAST -> room 5 (AN ERODED BANK)
    DB DIR_WEST,ROOM_ID_OPEN_CLEARING ; 762D: WEST -> room 22 (AN OPEN CLEARING)
    DB MOVEMENT_END ; 762F: no more direction/destination pairs

; Normal exits for room 2: A JUNGLE CLEARING.
MOVE_JUNGLE_CLEARING:
    DB DIR_SOUTH,ROOM_ID_JUNGLE_THICKET ; 7630: SOUTH -> room 3 (A JUNGLE THICKET)
    DB DIR_WEST,ROOM_ID_BURNT_BUSHES ; 7632: WEST -> room 23 (BURNT BUSHES)
    DB MOVEMENT_END ; 7634: no more direction/destination pairs

; Normal exits for room 3: A JUNGLE THICKET.
MOVE_JUNGLE_THICKET:
    DB DIR_NORTH,ROOM_ID_JUNGLE_CLEARING ; 7635: NORTH -> room 2 (A JUNGLE CLEARING)
    DB DIR_SOUTH,ROOM_ID_GIANT_FOREST ; 7637: SOUTH -> room 1 (A GIANT FOREST)
    DB DIR_EAST,ROOM_ID_GRASS_PLAIN ; 7639: EAST -> room 4 (A GRASS PLAIN)
    DB MOVEMENT_END ; 763B: no more direction/destination pairs

; Normal exits for room 4: A GRASS PLAIN.
MOVE_GRASS_PLAIN:
    DB DIR_SOUTH,ROOM_ID_ERODED_BANK ; 763C: SOUTH -> room 5 (AN ERODED BANK)
    DB DIR_WEST,ROOM_ID_JUNGLE_THICKET ; 763E: WEST -> room 3 (A JUNGLE THICKET)
    DB MOVEMENT_END ; 7640: no more direction/destination pairs

; Normal exits for room 5: AN ERODED BANK.
MOVE_ERODED_BANK:
    DB DIR_NORTH,ROOM_ID_GRASS_PLAIN ; 7641: NORTH -> room 4 (A GRASS PLAIN)
    DB DIR_WEST,ROOM_ID_GIANT_FOREST ; 7643: WEST -> room 1 (A GIANT FOREST)
    DB MOVEMENT_END ; 7645: no more direction/destination pairs

; Normal exits for room 6: A ROCKY SLOPE.
MOVE_ROCKY_SLOPE:
    DB DIR_NORTH,ROOM_ID_ERODED_BANK ; 7646: NORTH -> room 5 (AN ERODED BANK)
    DB DIR_EAST,ROOM_ID_STITCHED_SWAMP ; 7648: EAST -> room 7 (A STICHED SWAMP)
    DB MOVEMENT_END ; 764A: no more direction/destination pairs

; Normal exits for room 7: A STICHED SWAMP.
MOVE_STITCHED_SWAMP:
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_11 ; 764B: SOUTH -> room 11 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_13 ; 764D: EAST -> room 13 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_ROCKY_SLOPE ; 764F: WEST -> room 6 (A ROCKY SLOPE)
    DB MOVEMENT_END ; 7651: no more direction/destination pairs

; Normal exits for room 8: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_08:
    DB DIR_NORTH,ROOM_ID_STITCHED_SWAMP ; 7652: NORTH -> room 7 (A STICHED SWAMP)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_14 ; 7654: SOUTH -> room 14 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_12 ; 7656: EAST -> room 12 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_SINKING_SWAMP_10 ; 7658: WEST -> room 10 (A SINKING SWAMP.YOU ARE SINKING!)
    DB MOVEMENT_END ; 765A: no more direction/destination pairs

; Normal exits for room 9: A MARSH LAND.
MOVE_MARSH_LAND:
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_10 ; 765B: SOUTH -> room 10 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_UP,ROOM_ID_MINING_GROUND ; 765D: UP -> room 15 (A MINING GROUND. ABOVE)
    DB MOVEMENT_END ; 765F: no more direction/destination pairs

; Normal exits for room 10: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_10:
    DB DIR_NORTH,ROOM_ID_MARSH_LAND ; 7660: NORTH -> room 9 (A MARSH LAND)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_14 ; 7662: SOUTH -> room 14 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_08 ; 7664: EAST -> room 8 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_SINKING_SWAMP_12 ; 7666: WEST -> room 12 (A SINKING SWAMP.YOU ARE SINKING!)
    DB MOVEMENT_END ; 7668: no more direction/destination pairs

; Normal exits for room 11: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_11:
    DB DIR_NORTH,ROOM_ID_STITCHED_SWAMP ; 7669: NORTH -> room 7 (A STICHED SWAMP)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_14 ; 766B: SOUTH -> room 14 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_08 ; 766D: EAST -> room 8 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_SINKING_SWAMP_12 ; 766F: WEST -> room 12 (A SINKING SWAMP.YOU ARE SINKING!)
    DB MOVEMENT_END ; 7671: no more direction/destination pairs

; Normal exits for room 12: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_12:
    DB DIR_NORTH,ROOM_ID_STITCHED_SWAMP ; 7672: NORTH -> room 7 (A STICHED SWAMP)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_11 ; 7674: SOUTH -> room 11 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_14 ; 7676: EAST -> room 14 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_SINKING_SWAMP_13 ; 7678: WEST -> room 13 (A SINKING SWAMP.YOU ARE SINKING!)
    DB MOVEMENT_END ; 767A: no more direction/destination pairs

; Normal exits for room 13: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_13:
    DB DIR_NORTH,ROOM_ID_SINKING_SWAMP_12 ; 767B: NORTH -> room 12 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_08 ; 767D: SOUTH -> room 8 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_14 ; 767F: EAST -> room 14 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_STITCHED_SWAMP ; 7681: WEST -> room 7 (A STICHED SWAMP)
    DB MOVEMENT_END ; 7683: no more direction/destination pairs

; Normal exits for room 14: A SINKING SWAMP.YOU ARE SINKING!.
MOVE_SINKING_SWAMP_14:
    DB DIR_NORTH,ROOM_ID_STITCHED_SWAMP ; 7684: NORTH -> room 7 (A STICHED SWAMP)
    DB DIR_SOUTH,ROOM_ID_SINKING_SWAMP_12 ; 7686: SOUTH -> room 12 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_EAST,ROOM_ID_SINKING_SWAMP_11 ; 7688: EAST -> room 11 (A SINKING SWAMP.YOU ARE SINKING!)
    DB DIR_WEST,ROOM_ID_SINKING_SWAMP_13 ; 768A: WEST -> room 13 (A SINKING SWAMP.YOU ARE SINKING!)
    DB MOVEMENT_END ; 768C: no more direction/destination pairs

; Normal exits for room 15: A MINING GROUND. ABOVE.
MOVE_MINING_GROUND:
    DB DIR_UP,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 768D: UP -> room 17 (AN AUTOMATIC TIPPER TRUCK)
    DB DIR_DOWN,ROOM_ID_MARSH_LAND ; 768F: DOWN -> room 9 (A MARSH LAND)
    DB MOVEMENT_END ; 7691: no more direction/destination pairs

; Normal exits for room 16: A ROCK TUNNEL.
MOVE_ROCK_TUNNEL:
    DB DIR_NORTH,ROOM_ID_MINING_GROUND ; 7692: NORTH -> room 15 (A MINING GROUND. ABOVE)
    DB DIR_SOUTH,ROOM_ID_LONG_TUNNEL ; 7694: SOUTH -> room 20 (A LONG TUNNEL)
    DB DIR_DOWN,ROOM_ID_ROCK_CELL ; 7696: DOWN -> room 19 (A ROCK CELL)
    DB MOVEMENT_END ; 7698: no more direction/destination pairs

; Normal exits for room 17: AN AUTOMATIC TIPPER TRUCK.
MOVE_AUTOMATIC_TIPPER_TRUCK:
    DB DIR_DOWN,ROOM_ID_MINING_GROUND ; 7699: DOWN -> room 15 (A MINING GROUND. ABOVE)
    DB MOVEMENT_END ; 769B: no more direction/destination pairs

; Normal exits for room 18: ROCKY GROUND.THERE IS A ROCK.
MOVE_ROCKY_GROUND:
    DB DIR_NORTH,ROOM_ID_DRIED_RIVER_BED ; 769C: NORTH -> room 27 (A DRIED RIVER BED)
    DB MOVEMENT_END ; 769E: no more direction/destination pairs

; Normal exits for room 19: A ROCK CELL.
MOVE_ROCK_CELL:
    DB MOVEMENT_END ; 769F: no more direction/destination pairs

; Normal exits for room 20: A LONG TUNNEL.
MOVE_LONG_TUNNEL:
    DB DIR_NORTH,ROOM_ID_ROCK_TUNNEL ; 76A0: NORTH -> room 16 (A ROCK TUNNEL)
    DB DIR_UP,ROOM_ID_MINE_ENTRANCE ; 76A2: UP -> room 21 (A MINE ENTRANCE)
    DB MOVEMENT_END ; 76A4: no more direction/destination pairs

; Normal exits for room 21: A MINE ENTRANCE.
MOVE_MINE_ENTRANCE:
    DB DIR_SOUTH,ROOM_ID_LANDING_CLEARING ; 76A5: SOUTH -> room 32 (A LANDING CLEARING)
    DB DIR_WEST,ROOM_ID_ROCKY_PLAIN ; 76A7: WEST -> room 33 (A ROCKY PLAIN)
    DB DIR_DOWN,ROOM_ID_LONG_TUNNEL ; 76A9: DOWN -> room 20 (A LONG TUNNEL)
    DB MOVEMENT_END ; 76AB: no more direction/destination pairs

; Normal exits for room 22: AN OPEN CLEARING.
MOVE_OPEN_CLEARING:
    DB DIR_EAST,ROOM_ID_GIANT_FOREST ; 76AC: EAST -> room 1 (A GIANT FOREST)
    DB DIR_WEST,ROOM_ID_DRIED_RIVER_BED ; 76AE: WEST -> room 27 (A DRIED RIVER BED)
    DB MOVEMENT_END ; 76B0: no more direction/destination pairs

; Normal exits for room 23: BURNT BUSHES.
MOVE_BURNT_BUSHES:
    DB DIR_SOUTH,ROOM_ID_JUNGLE_TRAIL ; 76B1: SOUTH -> room 28 (A JUNGLE TRAIL)
    DB DIR_EAST,ROOM_ID_JUNGLE_CLEARING ; 76B3: EAST -> room 2 (A JUNGLE CLEARING)
    DB DIR_WEST,ROOM_ID_AIRCRAFT_WRECKAGE ; 76B5: WEST -> room 24 (AN AIRCRAFT WRECKAGE)
    DB MOVEMENT_END ; 76B7: no more direction/destination pairs

; Normal exits for room 24: AN AIRCRAFT WRECKAGE.
MOVE_AIRCRAFT_WRECKAGE:
    DB DIR_SOUTH,ROOM_ID_GUARDED_CLEARING ; 76B8: SOUTH -> room 25 (A GUARDED CLEARING)
    DB DIR_EAST,ROOM_ID_BURNT_BUSHES ; 76BA: EAST -> room 23 (BURNT BUSHES)
    DB MOVEMENT_END ; 76BC: no more direction/destination pairs

; Normal exits for room 25: A GUARDED CLEARING.
MOVE_GUARDED_CLEARING:
    DB DIR_NORTH,ROOM_ID_AIRCRAFT_WRECKAGE ; 76BD: NORTH -> room 24 (AN AIRCRAFT WRECKAGE)
    DB DIR_EAST,ROOM_ID_JUNGLE_TRAIL ; 76BF: EAST -> room 28 (A JUNGLE TRAIL)
    DB MOVEMENT_END ; 76C1: no more direction/destination pairs

; Normal exits for room 26: A GUARDS HUT.
MOVE_GUARDS_HUT:
    DB DIR_NORTH,ROOM_ID_GUARDED_CLEARING ; 76C2: NORTH -> room 25 (A GUARDED CLEARING)
    DB DIR_SOUTH,ROOM_ID_RIVER_COVE ; 76C4: SOUTH -> room 55 (A RIVER COVE)
    DB MOVEMENT_END ; 76C6: no more direction/destination pairs

; Normal exits for room 27: A DRIED RIVER BED.
MOVE_DRIED_RIVER_BED:
    DB DIR_NORTH,ROOM_ID_JUNGLE_TRAIL ; 76C7: NORTH -> room 28 (A JUNGLE TRAIL)
    DB DIR_SOUTH,ROOM_ID_ROCKY_GROUND ; 76C9: SOUTH -> room 18 (ROCKY GROUND.THERE IS A ROCK)
    DB DIR_EAST,ROOM_ID_OPEN_CLEARING ; 76CB: EAST -> room 22 (AN OPEN CLEARING)
    DB MOVEMENT_END ; 76CD: no more direction/destination pairs

; Normal exits for room 28: A JUNGLE TRAIL.
MOVE_JUNGLE_TRAIL:
    DB DIR_NORTH,ROOM_ID_BURNT_BUSHES ; 76CE: NORTH -> room 23 (BURNT BUSHES)
    DB DIR_SOUTH,ROOM_ID_DRIED_RIVER_BED ; 76D0: SOUTH -> room 27 (A DRIED RIVER BED)
    DB DIR_WEST,ROOM_ID_GUARDED_CLEARING ; 76D2: WEST -> room 25 (A GUARDED CLEARING)
    DB MOVEMENT_END ; 76D4: no more direction/destination pairs

; Normal exits for room 29: A RIVER BANK.
MOVE_RIVER_BANK:
    DB DIR_EAST,ROOM_ID_MOUNTAIN_SHELTER ; 76D5: EAST -> room 30 (A MOUNTAIN SHELTER)
    DB MOVEMENT_END ; 76D7: no more direction/destination pairs

; Normal exits for room 30: A MOUNTAIN SHELTER.
MOVE_MOUNTAIN_SHELTER:
    DB DIR_WEST,ROOM_ID_RIVER_BANK ; 76D8: WEST -> room 29 (A RIVER BANK)
    DB MOVEMENT_END ; 76DA: no more direction/destination pairs

; Normal exits for room 31: OPEN SEA AND ARE DRIFTING.
MOVE_OPEN_SEA_AND_ARE_DRIFTING:
    DB MOVEMENT_END ; 76DB: no more direction/destination pairs

; Normal exits for room 32: A LANDING CLEARING.
MOVE_LANDING_CLEARING:
    DB DIR_NORTH,ROOM_ID_MINE_ENTRANCE ; 76DC: NORTH -> room 21 (A MINE ENTRANCE)
    DB DIR_WEST,ROOM_ID_CONTROL_HUT ; 76DE: WEST -> room 34 (A CONTROL HUT)
    DB MOVEMENT_END ; 76E0: no more direction/destination pairs

; Normal exits for room 33: A ROCKY PLAIN.
MOVE_ROCKY_PLAIN:
    DB DIR_SOUTH,ROOM_ID_CONTROL_HUT ; 76E1: SOUTH -> room 34 (A CONTROL HUT)
    DB DIR_EAST,ROOM_ID_MINE_ENTRANCE ; 76E3: EAST -> room 21 (A MINE ENTRANCE)
    DB MOVEMENT_END ; 76E5: no more direction/destination pairs

; Normal exits for room 34: A CONTROL HUT.
MOVE_CONTROL_HUT:
    DB DIR_NORTH,ROOM_ID_ROCKY_PLAIN ; 76E6: NORTH -> room 33 (A ROCKY PLAIN)
    DB DIR_EAST,ROOM_ID_LANDING_CLEARING ; 76E8: EAST -> room 32 (A LANDING CLEARING)
    DB DIR_UP,ROOM_ID_ROCKY_SLOPE_35 ; 76EA: UP -> room 35 (A ROCKY SLOPE)
    DB MOVEMENT_END ; 76EC: no more direction/destination pairs

; Normal exits for room 35: A ROCKY SLOPE.
MOVE_ROCKY_SLOPE_35:
    DB DIR_SOUTH,ROOM_ID_GUARDED_RAVINE ; 76ED: SOUTH -> room 36 (A GUARDED RAVINE)
    DB DIR_DOWN,ROOM_ID_CONTROL_HUT ; 76EF: DOWN -> room 34 (A CONTROL HUT)
    DB MOVEMENT_END ; 76F1: no more direction/destination pairs

; Normal exits for room 36: A GUARDED RAVINE.
MOVE_GUARDED_RAVINE:
    DB DIR_NORTH,ROOM_ID_ROCKY_SLOPE_35 ; 76F2: NORTH -> room 35 (A ROCKY SLOPE)
    DB DIR_SOUTH,ROOM_ID_VOLCANO_TOP ; 76F4: SOUTH -> room 37 (A VOLCANOE TOP)
    DB MOVEMENT_END ; 76F6: no more direction/destination pairs

; Normal exits for room 37: A VOLCANOE TOP.
MOVE_VOLCANO_TOP:
    DB DIR_NORTH,ROOM_ID_GUARDED_RAVINE ; 76F7: NORTH -> room 36 (A GUARDED RAVINE)
    DB DIR_DOWN,ROOM_ID_METAL_PLATFORM ; 76F9: DOWN -> room 38 (A METAL PLATFORM)
    DB MOVEMENT_END ; 76FB: no more direction/destination pairs

; Normal exits for room 38: A METAL PLATFORM.
MOVE_METAL_PLATFORM:
    DB DIR_UP,ROOM_ID_VOLCANO_TOP ; 76FC: UP -> room 37 (A VOLCANOE TOP)
    DB MOVEMENT_END ; 76FE: no more direction/destination pairs

; Normal exits for room 39: A MAIN CORRIDOOR.
MOVE_MAIN_CORRIDOR:
    DB DIR_NORTH,ROOM_ID_METAL_PLATFORM ; 76FF: NORTH -> room 38 (A METAL PLATFORM)
    DB DIR_SOUTH,ROOM_ID_PICTURE_GALLERY ; 7701: SOUTH -> room 43 (A PICTURE GALLERY)
    DB DIR_EAST,ROOM_ID_WAITING_ROOM ; 7703: EAST -> room 40 (A WAITING ROOM)
    DB MOVEMENT_END ; 7705: no more direction/destination pairs

; Normal exits for room 40: A WAITING ROOM.
MOVE_WAITING_ROOM:
    DB DIR_EAST,ROOM_ID_SAFE_ROOM ; 7706: EAST -> room 41 (A SAFE ROOM)
    DB DIR_WEST,ROOM_ID_MAIN_CORRIDOR ; 7708: WEST -> room 39 (A MAIN CORRIDOOR)
    DB DIR_DOWN,ROOM_ID_OFFICE ; 770A: DOWN -> room 42 (AN OFFICE)
    DB MOVEMENT_END ; 770C: no more direction/destination pairs

; Normal exits for room 41: A SAFE ROOM.
MOVE_SAFE_ROOM:
    DB DIR_SOUTH,ROOM_ID_OFFICE ; 770D: SOUTH -> room 42 (AN OFFICE)
    DB DIR_WEST,ROOM_ID_WAITING_ROOM ; 770F: WEST -> room 40 (A WAITING ROOM)
    DB MOVEMENT_END ; 7711: no more direction/destination pairs

; Normal exits for room 42: AN OFFICE.
MOVE_OFFICE:
    DB DIR_NORTH,ROOM_ID_SAFE_ROOM ; 7712: NORTH -> room 41 (A SAFE ROOM)
    DB DIR_WEST,ROOM_ID_PICTURE_GALLERY ; 7714: WEST -> room 43 (A PICTURE GALLERY)
    DB DIR_UP,ROOM_ID_WAITING_ROOM ; 7716: UP -> room 40 (A WAITING ROOM)
    DB MOVEMENT_END ; 7718: no more direction/destination pairs

; Normal exits for room 43: A PICTURE GALLERY.
MOVE_PICTURE_GALLERY:
    DB DIR_NORTH,ROOM_ID_MAIN_CORRIDOR ; 7719: NORTH -> room 39 (A MAIN CORRIDOOR)
    DB DIR_SOUTH,ROOM_ID_GUARDS_ROOM ; 771B: SOUTH -> room 44 (A GUARDS ROOM)
    DB DIR_EAST,ROOM_ID_OFFICE ; 771D: EAST -> room 42 (AN OFFICE)
    DB MOVEMENT_END ; 771F: no more direction/destination pairs

; Normal exits for room 44: A GUARDS ROOM.
MOVE_GUARDS_ROOM:
    DB DIR_NORTH,ROOM_ID_PICTURE_GALLERY ; 7720: NORTH -> room 43 (A PICTURE GALLERY)
    DB DIR_SOUTH,ROOM_ID_OPERATING_ROOM ; 7722: SOUTH -> room 45 (AN OPERATING ROOM)
    DB DIR_EAST,ROOM_ID_MESS_ROOM ; 7724: EAST -> room 47 (A MESS ROOM)
    DB MOVEMENT_END ; 7726: no more direction/destination pairs

; Normal exits for room 45: AN OPERATING ROOM.
MOVE_OPERATING_ROOM:
    DB DIR_NORTH,ROOM_ID_GUARDS_ROOM ; 7727: NORTH -> room 44 (A GUARDS ROOM)
    DB DIR_EAST,ROOM_ID_HELIPORT ; 7729: EAST -> room 46 (A HELIPORT.A HELICOPTER IS ABOVE YOU)
    DB MOVEMENT_END ; 772B: no more direction/destination pairs

; Normal exits for room 46: A HELIPORT.A HELICOPTER IS ABOVE YOU.
MOVE_HELIPORT:
    DB DIR_NORTH,ROOM_ID_MESS_ROOM ; 772C: NORTH -> room 47 (A MESS ROOM)
    DB DIR_WEST,ROOM_ID_OPERATING_ROOM ; 772E: WEST -> room 45 (AN OPERATING ROOM)
    DB DIR_UP,ROOM_ID_HELICOPTER ; 7730: UP -> room 60 (A HELICOPTER)
    DB MOVEMENT_END ; 7732: no more direction/destination pairs

; Normal exits for room 47: A MESS ROOM.
MOVE_MESS_ROOM:
    DB DIR_SOUTH,ROOM_ID_HELIPORT ; 7733: SOUTH -> room 46 (A HELIPORT.A HELICOPTER IS ABOVE YOU)
    DB DIR_WEST,ROOM_ID_GUARDS_ROOM ; 7735: WEST -> room 44 (A GUARDS ROOM)
    DB MOVEMENT_END ; 7737: no more direction/destination pairs

; Normal exits for room 48: AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT.
MOVE_AIR_ABOVE_VOLCANO:
    DB DIR_NORTH,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7738: NORTH -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_SOUTH,ROOM_ID_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 773A: SOUTH -> room 49 (AIR ABOVE AN ANTI-AIRCRAFT GUN)
    DB DIR_EAST,ROOM_ID_AIR_ABOVE_THE_LAND_56 ; 773C: EAST -> room 56 (AIR ABOVE THE LAND)
    DB DIR_WEST,ROOM_ID_AIR_ABOVE_THE_SEA_51 ; 773E: WEST -> room 51 (AIR ABOVE THE SEA)
    DB MOVEMENT_END ; 7740: no more direction/destination pairs

; Normal exits for room 49: AIR ABOVE AN ANTI-AIRCRAFT GUN.
MOVE_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN:
    DB MOVEMENT_END ; 7741: no more direction/destination pairs

; Normal exits for room 50: AIR ABOVE THE SEA.
MOVE_AIR_ABOVE_THE_SEA_50:
    DB DIR_NORTH,ROOM_ID_AIR_ABOVE_THE_SEA_51 ; 7742: NORTH -> room 51 (AIR ABOVE THE SEA)
    DB DIR_SOUTH,ROOM_ID_AIR_ABOVE_THE_SEA_52 ; 7744: SOUTH -> room 52 (AIR ABOVE THE SEA)
    DB DIR_EAST,ROOM_ID_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 7746: EAST -> room 49 (AIR ABOVE AN ANTI-AIRCRAFT GUN)
    DB DIR_WEST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7748: WEST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB MOVEMENT_END ; 774A: no more direction/destination pairs

; Normal exits for room 51: AIR ABOVE THE SEA.
MOVE_AIR_ABOVE_THE_SEA_51:
    DB DIR_NORTH,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 774B: NORTH -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_SOUTH,ROOM_ID_AIR_ABOVE_THE_SEA_50 ; 774D: SOUTH -> room 50 (AIR ABOVE THE SEA)
    DB DIR_EAST,ROOM_ID_AIR_ABOVE_VOLCANO ; 774F: EAST -> room 48 (AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT)
    DB DIR_WEST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7751: WEST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB MOVEMENT_END ; 7753: no more direction/destination pairs

; Normal exits for room 52: AIR ABOVE THE SEA.
MOVE_AIR_ABOVE_THE_SEA_52:
    DB DIR_NORTH,ROOM_ID_AIR_ABOVE_THE_SEA_50 ; 7754: NORTH -> room 50 (AIR ABOVE THE SEA)
    DB DIR_SOUTH,ROOM_ID_AIRCRAFT_CARRIER ; 7756: SOUTH -> room 53 (AIRCRAFT CARRIER)
    DB DIR_EAST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7758: EAST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_WEST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 775A: WEST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB MOVEMENT_END ; 775C: no more direction/destination pairs

; Normal exits for room 53: AIRCRAFT CARRIER.
MOVE_AIRCRAFT_CARRIER:
    DB MOVEMENT_END ; 775D: no more direction/destination pairs

; Normal exits for room 54: A THICK CLOUD AND ARE LOST!.
MOVE_THICK_CLOUD_AND_ARE_LOST:
    DB MOVEMENT_END ; 775E: no more direction/destination pairs

; Normal exits for room 55: A RIVER COVE.
MOVE_RIVER_COVE:
    DB DIR_NORTH,ROOM_ID_GUARDS_HUT ; 775F: NORTH -> room 26 (A GUARDS HUT)
    DB MOVEMENT_END ; 7761: no more direction/destination pairs

; Normal exits for room 56: AIR ABOVE THE LAND.
MOVE_AIR_ABOVE_THE_LAND_56:
    DB DIR_NORTH,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7762: NORTH -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_SOUTH,ROOM_ID_AIR_ABOVE_THE_LAND_57 ; 7764: SOUTH -> room 57 (AIR ABOVE THE LAND)
    DB DIR_EAST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7766: EAST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_WEST,ROOM_ID_AIR_ABOVE_VOLCANO ; 7768: WEST -> room 48 (AIR ABOVE VOLCANOE.AN ANTI-AIRCRAFT)
    DB MOVEMENT_END ; 776A: no more direction/destination pairs

; Normal exits for room 57: AIR ABOVE THE LAND.
MOVE_AIR_ABOVE_THE_LAND_57:
    DB DIR_NORTH,ROOM_ID_AIR_ABOVE_THE_LAND_56 ; 776B: NORTH -> room 56 (AIR ABOVE THE LAND)
    DB DIR_SOUTH,ROOM_ID_AIR_ABOVE_THE_SEA_52 ; 776D: SOUTH -> room 52 (AIR ABOVE THE SEA)
    DB DIR_EAST,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 776F: EAST -> room 54 (A THICK CLOUD AND ARE LOST!)
    DB DIR_WEST,ROOM_ID_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 7771: WEST -> room 49 (AIR ABOVE AN ANTI-AIRCRAFT GUN)
    DB MOVEMENT_END ; 7773: no more direction/destination pairs

; Normal exits for room 58: MID AIR.
MOVE_MID_AIR:
    DB MOVEMENT_END ; 7774: no more direction/destination pairs

; Normal exits for room 59: A DARK BUNDLE.
MOVE_PARACHUTE_BUNDLE:
    DB MOVEMENT_END ; 7775: no more direction/destination pairs

; Normal exits for room 60: A HELICOPTER.
MOVE_HELICOPTER:
    DB DIR_DOWN,ROOM_ID_HELIPORT ; 7776: DOWN -> room 46 (A HELIPORT.A HELICOPTER IS ABOVE YOU)
    DB MOVEMENT_END ; 7778: no more direction/destination pairs

; 132 entries of four ASCII bytes plus token ID; $FF sentinel at $7A0D. Includes verbs and nouns in one scan.
DICTIONARY:
    DB "UP  ",DIR_UP ; 7779: "UP  " -> $01

; Dictionary word "U   ", fixed four-byte text plus token $01.
WORD_777E_U:
    DB "U   ",DIR_UP ; 777E: "U   " -> $01

; Dictionary word "DOWN", fixed four-byte text plus token $02.
WORD_7783_DOWN:
    DB "DOWN",DIR_DOWN ; 7783: "DOWN" -> $02

; Dictionary word "D   ", fixed four-byte text plus token $02.
WORD_7788_D:
    DB "D   ",DIR_DOWN ; 7788: "D   " -> $02

; Dictionary word "NORT", fixed four-byte text plus token $03.
WORD_778D_NORT:
    DB "NORT",DIR_NORTH ; 778D: "NORT" -> $03

; Dictionary word "N   ", fixed four-byte text plus token $03.
WORD_7792_N:
    DB "N   ",DIR_NORTH ; 7792: "N   " -> $03

; Dictionary word "SOUT", fixed four-byte text plus token $04.
WORD_7797_SOUT:
    DB "SOUT",DIR_SOUTH ; 7797: "SOUT" -> $04

; Dictionary word "S   ", fixed four-byte text plus token $04.
WORD_779C_S:
    DB "S   ",DIR_SOUTH ; 779C: "S   " -> $04

; Dictionary word "EAST", fixed four-byte text plus token $05.
WORD_77A1_EAST:
    DB "EAST",DIR_EAST ; 77A1: "EAST" -> $05

; Dictionary word "E   ", fixed four-byte text plus token $05.
WORD_77A6_E:
    DB "E   ",DIR_EAST ; 77A6: "E   " -> $05

; Dictionary word "WEST", fixed four-byte text plus token $06.
WORD_77AB_WEST:
    DB "WEST",DIR_WEST ; 77AB: "WEST" -> $06

; Dictionary word "W   ", fixed four-byte text plus token $06.
WORD_77B0_W:
    DB "W   ",DIR_WEST ; 77B0: "W   " -> $06

; Dictionary word "GET ", fixed four-byte text plus token $0D.
WORD_77B5_GET:
    DB "GET ",TOKEN_GET ; 77B5: "GET " -> $0D

; Dictionary word "PICK", fixed four-byte text plus token $0D.
WORD_77BA_PICK:
    DB "PICK",TOKEN_GET ; 77BA: "PICK" -> $0D

; Dictionary word "TAKE", fixed four-byte text plus token $0D.
WORD_77BF_TAKE:
    DB "TAKE",TOKEN_GET ; 77BF: "TAKE" -> $0D

; Dictionary word "DROP", fixed four-byte text plus token $0E.
WORD_77C4_DROP:
    DB "DROP",TOKEN_DROP ; 77C4: "DROP" -> $0E

; Dictionary word "PUT ", fixed four-byte text plus token $0E.
WORD_77C9_PUT:
    DB "PUT ",TOKEN_DROP ; 77C9: "PUT " -> $0E

; Dictionary word "UNST", fixed four-byte text plus token $0E.
WORD_77CE_UNST:
    DB "UNST",TOKEN_DROP ; 77CE: "UNST" -> $0E

; Dictionary word "REMO", fixed four-byte text plus token $0E.
WORD_77D3_REMO:
    DB "REMO",TOKEN_DROP ; 77D3: "REMO" -> $0E

; Dictionary word "REPL", fixed four-byte text plus token $0E.
WORD_77D8_REPL:
    DB "REPL",TOKEN_DROP ; 77D8: "REPL" -> $0E

; Dictionary word "PUSH", fixed four-byte text plus token $0F.
WORD_77DD_PUSH:
    DB "PUSH",TOKEN_PUSH ; 77DD: "PUSH" -> $0F

; Dictionary word "PRES", fixed four-byte text plus token $0F.
WORD_77E2_PRES:
    DB "PRES",TOKEN_PUSH ; 77E2: "PRES" -> $0F

; Dictionary word "TURN", fixed four-byte text plus token $0F.
WORD_77E7_TURN:
    DB "TURN",TOKEN_PUSH ; 77E7: "TURN" -> $0F

; Dictionary word "PULL", fixed four-byte text plus token $10.
WORD_77EC_PULL:
    DB "PULL",TOKEN_PULL_OR_OPEN ; 77EC: "PULL" -> $10

; Dictionary word "OPEN", fixed four-byte text plus token $10.
WORD_77F1_OPEN:
    DB "OPEN",TOKEN_PULL_OR_OPEN ; 77F1: "OPEN" -> $10

; Dictionary word "WEAR", fixed four-byte text plus token $11.
WORD_77F6_WEAR:
    DB "WEAR",TOKEN_WEAR ; 77F6: "WEAR" -> $11

; Dictionary word "ATTA", fixed four-byte text plus token $39.
WORD_77FB_ATTA:
    DB "ATTA",TOKEN_LANDING_LIGHT_OR_BULB ; 77FB: "ATTA" -> $39

; Dictionary word "STRA", fixed four-byte text plus token $11.
WORD_7800_STRA:
    DB "STRA",TOKEN_WEAR ; 7800: "STRA" -> $11

; Dictionary word "FEEL", fixed four-byte text plus token $12.
WORD_7805_FEEL:
    DB "FEEL",TOKEN_FEEL ; 7805: "FEEL" -> $12

; Dictionary word "GROP", fixed four-byte text plus token $12.
WORD_780A_GROP:
    DB "GROP",TOKEN_FEEL ; 780A: "GROP" -> $12

; Dictionary word "TOUC", fixed four-byte text plus token $12.
WORD_780F_TOUC:
    DB "TOUC",TOKEN_FEEL ; 780F: "TOUC" -> $12

; Dictionary word "MATC", fixed four-byte text plus token $13.
WORD_7814_MATC:
    DB "MATC",TOKEN_MATCH ; 7814: "MATC" -> $13

; Dictionary word "SPAR", fixed four-byte text plus token $13.
WORD_7819_SPAR:
    DB "SPAR",TOKEN_MATCH ; 7819: "SPAR" -> $13

; Dictionary word "GIVE", fixed four-byte text plus token $14.
WORD_781E_GIVE:
    DB "GIVE",TOKEN_GIVE ; 781E: "GIVE" -> $14

; Dictionary word "DONA", fixed four-byte text plus token $14.
WORD_7823_DONA:
    DB "DONA",TOKEN_GIVE ; 7823: "DONA" -> $14

; Dictionary word "RAPE", fixed four-byte text plus token $15.
WORD_7828_RAPE:
    DB "RAPE",TOKEN_ASSAULT_WOMAN ; 7828: "RAPE" -> $15

; Dictionary word "SCRE", fixed four-byte text plus token $15.
WORD_782D_SCRE:
    DB "SCRE",TOKEN_ASSAULT_WOMAN ; 782D: "SCRE" -> $15

; Dictionary word "FUCK", fixed four-byte text plus token $15.
WORD_7832_FUCK:
    DB "FUCK",TOKEN_ASSAULT_WOMAN ; 7832: "FUCK" -> $15

; Dictionary word "THRO", fixed four-byte text plus token $16.
WORD_7837_THRO:
    DB "THRO",TOKEN_THROW ; 7837: "THRO" -> $16

; Dictionary word "HURL", fixed four-byte text plus token $16.
WORD_783C_HURL:
    DB "HURL",TOKEN_THROW ; 783C: "HURL" -> $16

; Dictionary word "READ", fixed four-byte text plus token $18.
WORD_7841_READ:
    DB "READ",TOKEN_READ_OR_LOOK ; 7841: "READ" -> $18

; Dictionary word "LOOK", fixed four-byte text plus token $18.
WORD_7846_LOOK:
    DB "LOOK",TOKEN_READ_OR_LOOK ; 7846: "LOOK" -> $18

; Dictionary word "BRID", fixed four-byte text plus token $19.
WORD_784B_BRID:
    DB "BRID",TOKEN_BRIDGE_OR_LAY ; 784B: "BRID" -> $19

; Dictionary word "LAY ", fixed four-byte text plus token $19.
WORD_7850_LAY:
    DB "LAY ",TOKEN_BRIDGE_OR_LAY ; 7850: "LAY " -> $19

; Dictionary word "TIE ", fixed four-byte text plus token $1A.
WORD_7855_TIE:
    DB "TIE ",TOKEN_TIE ; 7855: "TIE " -> $1A

; Dictionary word "ATTA", fixed four-byte text plus token $1A.
WORD_785A_ATTA:
    DB "ATTA",TOKEN_TIE ; 785A: "ATTA" -> $1A; lookup selects $77FB first ($39)

; Dictionary word "FIX ", fixed four-byte text plus token $1A.
WORD_785F_FIX:
    DB "FIX ",TOKEN_TIE ; 785F: "FIX " -> $1A

; Dictionary word "UNSC", fixed four-byte text plus token $0E.
WORD_7864_UNSC:
    DB "UNSC",TOKEN_DROP ; 7864: "UNSC" -> $0E

; Dictionary word "FLIC", fixed four-byte text plus token $1C.
WORD_7869_FLIC:
    DB "FLIC",TOKEN_SWITCH ; 7869: "FLIC" -> $1C

; Dictionary word "SWIT", fixed four-byte text plus token $1C.
WORD_786E_SWIT:
    DB "SWIT",TOKEN_SWITCH ; 786E: "SWIT" -> $1C

; Dictionary word "ROTA", fixed four-byte text plus token $1C.
WORD_7873_ROTA:
    DB "ROTA",TOKEN_SWITCH ; 7873: "ROTA" -> $1C

; Dictionary word "INSE", fixed four-byte text plus token $1D.
WORD_7878_INSE:
    DB "INSE",TOKEN_INSERT ; 7878: "INSE" -> $1D

; Dictionary word "SHIN", fixed four-byte text plus token $1E.
WORD_787D_SHIN:
    DB "SHIN",TOKEN_SHINE ; 787D: "SHIN" -> $1E

; Dictionary word "POIN", fixed four-byte text plus token $1E.
WORD_7882_POIN:
    DB "POIN",TOKEN_SHINE ; 7882: "POIN" -> $1E

; Dictionary word "READ", fixed four-byte text plus token $1F.
WORD_7887_READ:
    DB "READ",TOKEN_READ_SHADOWED ; 7887: "READ" -> $1F; lookup selects $7841 first ($18)

; Dictionary word "SHOO", fixed four-byte text plus token $20.
WORD_788C_SHOO:
    DB "SHOO",TOKEN_SHOOT_OR_KILL ; 788C: "SHOO" -> $20

; Dictionary word "KILL", fixed four-byte text plus token $20.
WORD_7891_KILL:
    DB "KILL",TOKEN_SHOOT_OR_KILL ; 7891: "KILL" -> $20

; Dictionary word "CUPB", fixed four-byte text plus token $21.
WORD_7896_CUPB:
    DB "CUPB",TOKEN_CUPBOARD ; 7896: "CUPB" -> $21

; Dictionary word "2709", fixed four-byte text plus token $22.
WORD_789B_2709:
    DB "2709",TOKEN_SAFE_COMBINATION_2709 ; 789B: "2709" -> $22

; Dictionary word "PARA", fixed four-byte text plus token $23.
WORD_78A0_PARA:
    DB "PARA",TOKEN_PARACHUTE ; 78A0: "PARA" -> $23

; Dictionary word "STRA", fixed four-byte text plus token $23.
WORD_78A5_STRA:
    DB "STRA",TOKEN_PARACHUTE ; 78A5: "STRA" -> $23; lookup selects $7800 first ($11)

; Dictionary word "DOOR", fixed four-byte text plus token $24.
WORD_78AA_DOOR:
    DB "DOOR",TOKEN_DOOR_OR_LEVER ; 78AA: "DOOR" -> $24

; Dictionary word "LEVE", fixed four-byte text plus token $24.
WORD_78AF_LEVE:
    DB "LEVE",TOKEN_DOOR_OR_LEVER ; 78AF: "LEVE" -> $24

; Dictionary word "CORD", fixed four-byte text plus token $25.
WORD_78B4_CORD:
    DB "CORD",TOKEN_CORD ; 78B4: "CORD" -> $25

; Dictionary word "CORN", fixed four-byte text plus token $26.
WORD_78B9_CORN:
    DB "CORN",TOKEN_CORNER ; 78B9: "CORN" -> $26

; Dictionary word "STRI", fixed four-byte text plus token $27.
WORD_78BE_STRI:
    DB "STRI",TOKEN_STRING ; 78BE: "STRI" -> $27

; Dictionary word "LUCK", fixed four-byte text plus token $28.
WORD_78C3_LUCK:
    DB "LUCK",TOKEN_BEADS ; 78C3: "LUCK" -> $28

; Dictionary word "BEAD", fixed four-byte text plus token $28.
WORD_78C8_BEAD:
    DB "BEAD",TOKEN_BEADS ; 78C8: "BEAD" -> $28

; Dictionary word "PARO", fixed four-byte text plus token $29.
WORD_78CD_PARO:
    DB "PARO",TOKEN_GUARD ; 78CD: "PARO" -> $29

; Dictionary word "GUAR", fixed four-byte text plus token $29.
WORD_78D2_GUAR:
    DB "GUAR",TOKEN_GUARD ; 78D2: "GUAR" -> $29

; Dictionary word "KNIF", fixed four-byte text plus token $2A.
WORD_78D7_KNIF:
    DB "KNIF",TOKEN_KNIFE ; 78D7: "KNIF" -> $2A

; Dictionary word "TABL", fixed four-byte text plus token $2B.
WORD_78DC_TABL:
    DB "TABL",TOKEN_TABLE ; 78DC: "TABL" -> $2B

; Dictionary word "ROCK", fixed four-byte text plus token $2C.
WORD_78E1_ROCK:
    DB "ROCK",TOKEN_ROCK_OR_LEDGE ; 78E1: "ROCK" -> $2C

; Dictionary word "LEDG", fixed four-byte text plus token $2C.
WORD_78E6_LEDG:
    DB "LEDG",TOKEN_ROCK_OR_LEDGE ; 78E6: "LEDG" -> $2C

; Dictionary word "GRIP", fixed four-byte text plus token $2C.
WORD_78EB_GRIP:
    DB "GRIP",TOKEN_ROCK_OR_LEDGE ; 78EB: "GRIP" -> $2C

; Dictionary word "CREV", fixed four-byte text plus token $2D.
WORD_78F0_CREV:
    DB "CREV",TOKEN_CREVASSE ; 78F0: "CREV" -> $2D

; Dictionary word "BRAN", fixed four-byte text plus token $2E.
WORD_78F5_BRAN:
    DB "BRAN",TOKEN_BRANCH ; 78F5: "BRAN" -> $2E

; Dictionary word "STIC", fixed four-byte text plus token $2E.
WORD_78FA_STIC:
    DB "STIC",TOKEN_BRANCH ; 78FA: "STIC" -> $2E

; Dictionary word "TRUC", fixed four-byte text plus token $2F.
WORD_78FF_TRUC:
    DB "TRUC",TOKEN_TRUCK ; 78FF: "TRUC" -> $2F

; Dictionary word "BUTT", fixed four-byte text plus token $30.
WORD_7904_BUTT:
    DB "BUTT",TOKEN_STARTER_BUTTON ; 7904: "BUTT" -> $30

; Dictionary word "STAR", fixed four-byte text plus token $30.
WORD_7909_STAR:
    DB "STAR",TOKEN_STARTER_BUTTON ; 7909: "STAR" -> $30

; Dictionary word "PEDA", fixed four-byte text plus token $31.
WORD_790E_PEDA:
    DB "PEDA",TOKEN_PEDAL ; 790E: "PEDA" -> $31

; Dictionary word "BOAT", fixed four-byte text plus token $32.
WORD_7913_BOAT:
    DB "BOAT",TOKEN_BOAT ; 7913: "BOAT" -> $32

; Dictionary word "ROPE", fixed four-byte text plus token $33.
WORD_7918_ROPE:
    DB "ROPE",TOKEN_ROPE ; 7918: "ROPE" -> $33

; Dictionary word "NAT ", fixed four-byte text plus token $34.
WORD_791D_NAT:
    DB "NAT ",TOKEN_WOMAN ; 791D: "NAT " -> $34

; Dictionary word "WOMA", fixed four-byte text plus token $34.
WORD_7922_WOMA:
    DB "WOMA",TOKEN_WOMAN ; 7922: "WOMA" -> $34

; Dictionary word "PLAS", fixed four-byte text plus token $35.
WORD_7927_PLAS:
    DB "PLAS",TOKEN_EXPLOSIVE ; 7927: "PLAS" -> $35

; Dictionary word "EXPL", fixed four-byte text plus token $35.
WORD_792C_EXPL:
    DB "EXPL",TOKEN_EXPLOSIVE ; 792C: "EXPL" -> $35

; Dictionary word "DYNA", fixed four-byte text plus token $35.
WORD_7931_DYNA:
    DB "DYNA",TOKEN_EXPLOSIVE ; 7931: "DYNA" -> $35

; Dictionary word "STAR", fixed four-byte text plus token $36.
WORD_7936_STAR:
    DB "STAR",TOKEN_STARTER_BUTTON_SHADOWED ; 7936: "STAR" -> $36; lookup selects $7909 first ($30)

; Dictionary word "BUTT", fixed four-byte text plus token $36.
WORD_793B_BUTT:
    DB "BUTT",TOKEN_STARTER_BUTTON_SHADOWED ; 793B: "BUTT" -> $36; lookup selects $7904 first ($30)

; Dictionary word "PEDA", fixed four-byte text plus token $37.
WORD_7940_PEDA:
    DB "PEDA",TOKEN_PEDAL_SHADOWED ; 7940: "PEDA" -> $37; lookup selects $790E first ($31)

; Dictionary word "SWIT", fixed four-byte text plus token $38.
WORD_7945_SWIT:
    DB "SWIT",TOKEN_SWITCH_SHADOWED ; 7945: "SWIT" -> $38; lookup selects $786E first ($1C)

; Dictionary word "LAND", fixed four-byte text plus token $39.
WORD_794A_LAND:
    DB "LAND",TOKEN_LANDING_LIGHT_OR_BULB ; 794A: "LAND" -> $39

; Dictionary word "LIGH", fixed four-byte text plus token $39.
WORD_794F_LIGH:
    DB "LIGH",TOKEN_LANDING_LIGHT_OR_BULB ; 794F: "LIGH" -> $39

; Dictionary word "BULB", fixed four-byte text plus token $39.
WORD_7954_BULB:
    DB "BULB",TOKEN_LANDING_LIGHT_OR_BULB ; 7954: "BULB" -> $39

; Dictionary word "TANK", fixed four-byte text plus token $3A.
WORD_7959_TANK:
    DB "TANK",TOKEN_TANK ; 7959: "TANK" -> $3A

; Dictionary word "SMAL", fixed four-byte text plus token $3B.
WORD_795E_SMAL:
    DB "SMAL",TOKEN_PANEL_HOLE ; 795E: "SMAL" -> $3B

; Dictionary word "HOLE", fixed four-byte text plus token $3B.
WORD_7963_HOLE:
    DB "HOLE",TOKEN_PANEL_HOLE ; 7963: "HOLE" -> $3B

; Dictionary word "PEN ", fixed four-byte text plus token $3C.
WORD_7968_PEN:
    DB "PEN ",TOKEN_TORCH ; 7968: "PEN " -> $3C

; Dictionary word "TORC", fixed four-byte text plus token $3C.
WORD_796D_TORC:
    DB "TORC",TOKEN_TORCH ; 796D: "TORC" -> $3C

; Dictionary word "GUN ", fixed four-byte text plus token $3D.
WORD_7972_GUN:
    DB "GUN ",TOKEN_GUN ; 7972: "GUN " -> $3D

; Dictionary word "KNIF", fixed four-byte text plus token $3E.
WORD_7977_KNIF:
    DB "KNIF",TOKEN_KNIFE_SHADOWED ; 7977: "KNIF" -> $3E; lookup selects $78D7 first ($2A)

; Dictionary word "BRIE", fixed four-byte text plus token $3F.
WORD_797C_BRIE:
    DB "BRIE",TOKEN_BRIEFCASE ; 797C: "BRIE" -> $3F

; Dictionary word "SECR", fixed four-byte text plus token $40.
WORD_7981_SECR:
    DB "SECR",TOKEN_SECRET_PLANS ; 7981: "SECR" -> $40

; Dictionary word "PLAN", fixed four-byte text plus token $40.
WORD_7986_PLAN:
    DB "PLAN",TOKEN_SECRET_PLANS ; 7986: "PLAN" -> $40

; Dictionary word "SAFE", fixed four-byte text plus token $41.
WORD_798B_SAFE:
    DB "SAFE",TOKEN_SAFE ; 798B: "SAFE" -> $41

; Dictionary word "COLO", fixed four-byte text plus token $42.
WORD_7990_COLO:
    DB "COLO",TOKEN_COLONEL ; 7990: "COLO" -> $42

; Dictionary word "WORK", fixed four-byte text plus token $42.
WORD_7995_WORK:
    DB "WORK",TOKEN_COLONEL ; 7995: "WORK" -> $42

; Dictionary word "FLIG", fixed four-byte text plus token $43.
WORD_799A_FLIG:
    DB "FLIG",TOKEN_FLIGHT_OPERATOR ; 799A: "FLIG" -> $43

; Dictionary word "OPER", fixed four-byte text plus token $43.
WORD_799F_OPER:
    DB "OPER",TOKEN_FLIGHT_OPERATOR ; 799F: "OPER" -> $43

; Dictionary word "HELI", fixed four-byte text plus token $44.
WORD_79A4_HELI:
    DB "HELI",TOKEN_HELICOPTER ; 79A4: "HELI" -> $44

; Dictionary word "SIGN", fixed four-byte text plus token $45.
WORD_79A9_SIGN:
    DB "SIGN",TOKEN_SIGN ; 79A9: "SIGN" -> $45

; Dictionary word "AT  ", fixed four-byte text plus token $20.
WORD_79AE_AT:
    DB "AT  ",TOKEN_SHOOT_OR_KILL ; 79AE: "AT  " -> $20

; Dictionary word "GRAF", fixed four-byte text plus token $47.
WORD_79B3_GRAF:
    DB "GRAF",TOKEN_GRAFFITI ; 79B3: "GRAF" -> $47

; Dictionary word "ENTE", fixed four-byte text plus token $48.
WORD_79B8_ENTE:
    DB "ENTE",TOKEN_ENTER_OR_BOARD ; 79B8: "ENTE" -> $48

; Dictionary word "BOAR", fixed four-byte text plus token $48.
WORD_79BD_BOAR:
    DB "BOAR",TOKEN_ENTER_OR_BOARD ; 79BD: "BOAR" -> $48

; Dictionary word "YES ", fixed four-byte text plus token $49.
WORD_79C2_YES:
    DB "YES ",TOKEN_YES ; 79C2: "YES " -> $49

; Dictionary word "Y   ", fixed four-byte text plus token $49.
WORD_79C7_Y:
    DB "Y   ",TOKEN_YES ; 79C7: "Y   " -> $49

; Dictionary word "TO  ", fixed four-byte text plus token $4A.
WORD_79CC_TO:
    DB "TO  ",TOKEN_TO ; 79CC: "TO  " -> $4A

; Dictionary word "INTO", fixed four-byte text plus token $4B.
WORD_79D1_INTO:
    DB "INTO",TOKEN_INTO ; 79D1: "INTO" -> $4B

; Dictionary word "NO  ", fixed four-byte text plus token $4F.
WORD_79D6_NO:
    DB "NO  ",TOKEN_NO ; 79D6: "NO  " -> $4F

; Dictionary word "JACK", fixed four-byte text plus token $50.
WORD_79DB_JACK:
    DB "JACK",TOKEN_JACKET ; 79DB: "JACK" -> $50

; Dictionary word "COAT", fixed four-byte text plus token $50.
WORD_79E0_COAT:
    DB "COAT",TOKEN_JACKET ; 79E0: "COAT" -> $50

; Dictionary word "INVE", fixed four-byte text plus token $4C.
WORD_79E5_INVE:
    DB "INVE",TOKEN_INVENTORY ; 79E5: "INVE" -> $4C

; Dictionary word "I   ", fixed four-byte text plus token $4C.
WORD_79EA_I:
    DB "I   ",TOKEN_INVENTORY ; 79EA: "I   " -> $4C

; Dictionary word "REDE", fixed four-byte text plus token $4D.
WORD_79EF_REDE:
    DB "REDE",TOKEN_REDESCRIBE ; 79EF: "REDE" -> $4D

; Dictionary word "R   ", fixed four-byte text plus token $4D.
WORD_79F4_R:
    DB "R   ",TOKEN_REDESCRIBE ; 79F4: "R   " -> $4D

; Dictionary word "QUIT", fixed four-byte text plus token $4E.
WORD_79F9_QUIT:
    DB "QUIT",TOKEN_QUIT ; 79F9: "QUIT" -> $4E

; Dictionary word "STOP", fixed four-byte text plus token $4E.
WORD_79FE_STOP:
    DB "STOP",TOKEN_QUIT ; 79FE: "STOP" -> $4E

; Dictionary word "ABOR", fixed four-byte text plus token $4E.
WORD_7A03_ABOR:
    DB "ABOR",TOKEN_QUIT ; 7A03: "ABOR" -> $4E

; Dictionary word "HELP", fixed four-byte text plus token $51.
WORD_7A08_HELP:
    DB "HELP",TOKEN_HELP ; 7A08: "HELP" -> $51
    DB $FF ; 7A0D: end of dictionary

; Automatic six-byte rules, checked before command input.
; Auto rule 1 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 0 (AIRCRAFT); variable 4 (TURN_EVENT_COUNTER) equals 10.
; On pass: ACTIONS_AIRCRAFT_CRASH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
AUTO_RULES:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A0E: verb, noun ($FF=wildcard)
    DW COND_AIRCRAFT_TIMEOUT,ACTIONS_AIRCRAFT_CRASH

; Auto rule: room 58 and TURN_EVENT_COUNTER==5 -> fatal fall and retry. MCP keyboard play confirmed the outcome after five LOOK commands in mid-air.
; Auto rule 2 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 58 (MID AIR); variable 4 (TURN_EVENT_COUNTER) equals 5.
; On pass: ACTIONS_FATAL_FALL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_MID_AIR_TIMEOUT:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A14: verb, noun ($FF=wildcard)
    DW COND_MID_AIR_TIMEOUT,ACTIONS_FATAL_FALL

; Game rule decoded from the ordered rule table.
; Auto rule 3 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 25 (GUARDED CLEARING); object 5 (GUARD) is in the room, held or
; worn.
; On pass: ACTIONS_SAY_THE_GUARD_IS_PATROLING_TO_THE_SOUTH_7BEA. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_IN_GUARDED_CLEARING_GUARD_ACCESSIBLE_7A1A:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A1A: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_CLEARING_GUARD_ACCESSIBLE,ACTIONS_SAY_THE_GUARD_IS_PATROLING_TO_THE_SOUTH_7BEA

; Game rule decoded from the ordered rule table.
; Auto rule 4 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 26 (GUARDS HUT); object 5 (GUARD) is in the room, held or worn.
; On pass: ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_7BED. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_IN_GUARDS_HUT_GUARD_ACCESSIBLE_7A20:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A20: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_HUT_GUARD_ACCESSIBLE,ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_7BED

; Game rule decoded from the ordered rule table.
; Auto rule 5 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 26 (GUARDS HUT).
; On pass: ACTIONS_PRINT_BLANK_MESSAGE_16_7BF0. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_IN_GUARDS_HUT_7A26:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A26: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_HUT,ACTIONS_PRINT_BLANK_MESSAGE_16_7BF0

; With the journey flag set at the cove, offer to push off and prompt.
; Auto rule 6 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 55 (RIVER COVE); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
; On pass: ACTIONS_ASK_TO_PUSH_OFF_IN_BOAT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ASK_TO_PUSH_OFF_IN_BOAT:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A2C: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_COVE_BOAT_JOURNEY_ACTIVE_SET,ACTIONS_ASK_TO_PUSH_OFF_IN_BOAT

; With the journey flag set on the river bank, ask whether to get out. ACT_TELL leaves the auto scan before its later fatal duplicate predicate.
; Auto rule 7 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
; On pass: ACTIONS_ASK_TO_LEAVE_BOAT_AT_BANK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ASK_TO_LEAVE_BOAT_AT_BANK:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A32: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET,ACTIONS_ASK_TO_LEAVE_BOAT_AT_BANK

; Room 7 clears the turn/event counter and prompts, leaving the next prompt at one.
; Auto rule 8 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 7 (STITCHED SWAMP).
; On pass: ACTIONS_RESET_SINKING_COUNTER_IN_STITCHED_SWAMP. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_RESET_SINKING_COUNTER_IN_STITCHED_SWAMP:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A38: verb, noun ($FF=wildcard)
    DW COND_IN_STITCHED_SWAMP,ACTIONS_RESET_SINKING_COUNTER_IN_STITCHED_SWAMP

; Room 9 clears the turn/event counter and prompts, leaving the next prompt at one.
; Auto rule 9 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 9 (MARSH LAND).
; On pass: ACTIONS_RESET_SINKING_COUNTER_ON_MARSH_LAND. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_RESET_SINKING_COUNTER_ON_MARSH_LAND:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A3E: verb, noun ($FF=wildcard)
    DW COND_IN_MARSH_LAND,ACTIONS_RESET_SINKING_COUNTER_ON_MARSH_LAND

; Room 8 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 10 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 8 (SINKING SWAMP ROOM 8); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_8:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A44: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_8,ACTIONS_SWAMP_DROWNING_ENDING

; Room 10 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 11 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 10 (SINKING SWAMP ROOM 10); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_10:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A4A: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_10,ACTIONS_SWAMP_DROWNING_ENDING

; Room 11 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 12 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 11 (SINKING SWAMP ROOM 11); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_11:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A50: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_11,ACTIONS_SWAMP_DROWNING_ENDING

; Room 12 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 13 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 12 (SINKING SWAMP ROOM 12); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_12:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A56: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_12,ACTIONS_SWAMP_DROWNING_ENDING

; Room 13 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 14 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 13 (SINKING SWAMP ROOM 13); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_13:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A5C: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_13,ACTIONS_SWAMP_DROWNING_ENDING

; Room 14 and TURN_EVENT_COUNTER exactly eight trigger the shared drowning ending.
; Auto rule 15 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 14 (SINKING SWAMP ROOM 14); variable 4 (TURN_EVENT_COUNTER) equals
; 8.
; On pass: ACTIONS_SWAMP_DROWNING_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROWN_IN_SWAMP_14:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A62: verb, noun ($FF=wildcard)
    DW COND_SINKING_DEADLINE_IN_SWAMP_14,ACTIONS_SWAMP_DROWNING_ENDING

; Report engine noise in the cab if the engine flag is set.
; Auto rule 16 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; nonzero.
; On pass: ACTIONS_SAY_I_CAN_HEAR_THE_ENGINE_TURNING_7C02. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REPORT_RUNNING_TRUCK_ENGINE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A68: verb, noun ($FF=wildcard)
    DW COND_IN_TRUCK_ENGINE_RUNNING_SET,ACTIONS_SAY_I_CAN_HEAR_THE_ENGINE_TURNING_7C02

; Combine both accessible attachment objects into the joined rope and latch the connection.
; Auto rule 17 of 45: Automatic event (wildcard command).
; Requires ALL: object 36 (ROPE ATTACHED TO TRUCK) is in the room, held or worn; object 22 (ROPE
; ATTACHED TO A ROCK) is in the room, held or worn.
; On pass: ACTIONS_MERGE_SEPARATE_ROPE_ATTACHMENTS. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_JOIN_SEPARATE_ROPE_ATTACHMENTS:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A6E: verb, noun ($FF=wildcard)
    DW COND_ROPE_ON_TRUCK_ACCESSIBLE_ROPE_ON_ROCK_ACCESSIBLE,ACTIONS_MERGE_SEPARATE_ROPE_ATTACHMENTS

; At the mining ground, announce the south tunnel once the rock has moved.
; Auto rule 18 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is nonzero.
; On pass: ACTIONS_SAY_TO_THE_SOUTH_THERE_IS_A_TUNNEL_7C0E. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REVEAL_TUNNEL_EXIT_HINT:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A74: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_SET,ACTIONS_SAY_TO_THE_SOUTH_THERE_IS_A_TUNNEL_7C0E

; Game rule decoded from the ordered rule table.
; Auto rule 19 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 35 (ROCKY SLOPE 35); variable 10 (TANK_DIVERTED_TO_LANDING) is
; zero.
; On pass: ACTIONS_SAY_TO_THE_SOUTH_I_SEE_A_PATROLLING_TANK_7C11. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_IN_ROCKY_SLOPE_35_TANK_DIVERTED_TO_LANDING_7A7A:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A7A: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_SLOPE_35_TANK_DIVERTED_TO_LANDING_CLEAR,ACTIONS_SAY_TO_THE_SOUTH_I_SEE_A_PATROLLING_TANK_7C11

; Game rule decoded from the ordered rule table.
; Auto rule 20 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 36 (GUARDED RAVINE); variable 10 (TANK_DIVERTED_TO_LANDING) is
; zero.
; On pass: ACTIONS_SAY_THE_TANK_HAS_FIRED_A_SHELL_THAT_LANDS_UNDER_7C14. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_IN_GUARDED_RAVINE_TANK_DIVERTED_TO_LANDING_7A80:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A80: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_RAVINE_TANK_DIVERTED_TO_LANDING_CLEAR,ACTIONS_SAY_THE_TANK_HAS_FIRED_A_SHELL_THAT_LANDS_UNDER_7C14

; Offer a combination attempt in the safe room whenever SAFE_PROMPT_HANDLED is clear.
; Auto rule 21 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 41 (SAFE ROOM); variable 12 (SAFE_PROMPT_HANDLED) is zero.
; On pass: ACTIONS_ASK_FOR_SAFE_COMBINATION. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_OFFER_SAFE_COMBINATION:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A86: verb, noun ($FF=wildcard)
    DW COND_IN_SAFE_ROOM_SAFE_PROMPT_HANDLED_CLEAR,ACTIONS_ASK_FOR_SAFE_COMBINATION

; Clear the safe prompt flag if it was handled, then ask for a command before the later office reaction rules. MCP traced SOUTH from the safe room to this list at $7C1A with the colonel latch still clear.
; Auto rule 22 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 42 (OFFICE); variable 12 (SAFE_PROMPT_HANDLED) is nonzero.
; On pass: ACTIONS_RESET_SAFE_PROMPT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_RESET_SAFE_PROMPT_IN_OFFICE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A8C: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE_SAFE_PROMPT_HANDLED_SET,ACTIONS_RESET_SAFE_PROMPT

; Clear the safe prompt flag in the waiting room if it was handled.
; Auto rule 23 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 40 (WAITING ROOM); variable 12 (SAFE_PROMPT_HANDLED) is nonzero.
; On pass: ACTIONS_RESET_SAFE_PROMPT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_RESET_SAFE_PROMPT_IN_WAITING_ROOM:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A92: verb, noun ($FF=wildcard)
    DW COND_IN_WAITING_ROOM_SAFE_PROMPT_HANDLED_SET,ACTIONS_RESET_SAFE_PROMPT

; Office reaction while variable 14 is clear. MCP traced this list after both a missed command and a successful shot. The surprise prints and the latch is set even after the live colonel object has been removed.
; Auto rule 24 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 42 (OFFICE); variable 14 (COLONEL_REACTION_SHOWN) is zero.
; On pass: ACTIONS_SHOW_COLONEL_SURPRISE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_COLONEL_FIRST_REACTION:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A98: verb, noun ($FF=wildcard)
    DW COND_OFFICE_COLONEL_REACTION_PENDING,ACTIONS_SHOW_COLONEL_SURPRISE

; Office reaction after the surprise latch is set. Requires the live colonel object to be accessible. MCP reached its fatal action list after two rejected commands in the office.
; Auto rule 25 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 42 (OFFICE); variable 14 (COLONEL_REACTION_SHOWN) is nonzero;
; object 26 (COLONEL WORKING) is in the room, held or worn.
; On pass: ACTIONS_COLONEL_SHOOTS_PLAYER. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_COLONEL_DRAWS_PISTOL:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7A9E: verb, noun ($FF=wildcard)
    DW COND_OFFICE_COLONEL_REACTED_AND_ACCESSIBLE,ACTIONS_COLONEL_SHOOTS_PLAYER

; In room 44 with the jacket worn, the guard salutes and ACT_TELL ends the scan. MCP traced the action list at $7C25 on entry from the gallery.
; Auto rule 26 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 44 (GUARDS ROOM); object 48 (COLONELS JACKET) is worn.
; On pass: ACTIONS_GUARD_SALUTES_DISGUISE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GUARD_SALUTES_WORN_DISGUISE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AA4: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_ROOM_COLONELS_JACKET_WORN,ACTIONS_GUARD_SALUTES_DISGUISE

; Room 44 fallback after the worn-jacket test fails. MCP traced $7C28 and GAME_OVER with the jacket on the gallery floor and variable 17 still set.
; Auto rule 27 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 44 (GUARDS ROOM).
; On pass: ACTIONS_GUARD_SHOOTS_WITHOUT_DISGUISE. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GUARD_SHOOTS_WITHOUT_DISGUISE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AAA: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_ROOM,ACTIONS_GUARD_SHOOTS_WITHOUT_DISGUISE

; In room 45 with the jacket worn, the operator salutes and ACT_TELL ends the scan. MCP traced $7C37 and the next prompt with both operator flags clear.
; Auto rule 28 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 45 (OPERATING ROOM); object 48 (COLONELS JACKET) is worn.
; On pass: ACTIONS_OPERATOR_SALUTES_DISGUISE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_OPERATOR_SALUTES_WORN_DISGUISE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AB0: verb, noun ($FF=wildcard)
    DW COND_IN_OPERATING_ROOM_COLONELS_JACKET_WORN,ACTIONS_OPERATOR_SALUTES_DISGUISE

; Duplicates the condition at $7AB0, which ends the same automatic scan before this row can print the surprise line.
; Auto rule 29 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 45 (OPERATING ROOM); object 48 (COLONELS JACKET) is worn.
; On pass: ACTIONS_SHOW_FLIGHT_OPERATOR_SURPRISE. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_FLIGHT_OPERATOR_SURPRISE_SHADOWED:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AB6: verb, noun ($FF=wildcard)
    DW COND_IN_OPERATING_ROOM_COLONELS_JACKET_WORN,ACTIONS_SHOW_FLIGHT_OPERATOR_SURPRISE

; The room-44 guard rules at $7AA4 and $7AAA cover both jacket states and leave the scan before this escape row.
; Auto rule 30 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 44 (GUARDS ROOM).
; On pass: ACTIONS_REMOVE_ESCAPING_FLIGHT_OPERATOR. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_FLIGHT_OPERATOR_ESCAPE_SHADOWED:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7ABC: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_ROOM_AT_7BAD,ACTIONS_REMOVE_ESCAPING_FLIGHT_OPERATOR

; At the first flight location, report the carrier to the south and ask for the next command.
; Auto rule 31 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 48 (AIR ABOVE VOLCANO).
; On pass: ACTIONS_REPORT_CARRIER_SIGHTING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SHOW_CARRIER_FROM_VOLCANO:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AC2: verb, noun ($FF=wildcard)
    DW COND_IN_AIR_ABOVE_VOLCANO,ACTIONS_REPORT_CARRIER_SIGHTING

; At room 52, object 48 must be worn for the missile ending. This reads the object location directly, leaving the jacket-worn latch irrelevant.
; Auto rule 32 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 52 (AIR ABOVE THE SEA ROOM 52); object 48 (COLONELS JACKET) is
; worn.
; On pass: ACTIONS_HARRIER_MISSILE_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HARRIERS_ATTACK_WORN_DISGUISE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AC8: verb, noun ($FF=wildcard)
    DW COND_CARRIER_APPROACH_WITH_JACKET_WORN,ACTIONS_HARRIER_MISSILE_ENDING

; Entry to room 54 triggers the fuel-exhaustion ending immediately. The sole test is the room number.
; Auto rule 33 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 54 (THICK CLOUD AND ARE LOST).
; On pass: ACTIONS_CRASH_AFTER_CLOUD_FUEL_EXHAUSTION. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_FATAL_FLIGHT_IN_THICK_CLOUD:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7ACE: verb, noun ($FF=wildcard)
    DW COND_IN_THICK_CLOUD_ARE_LOST,ACTIONS_CRASH_AFTER_CLOUD_FUEL_EXHAUSTION

; At room 52 after the earlier worn-jacket check fails, print the carrier sighting and the harmless Harrier encounter.
; Auto rule 34 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 52 (AIR ABOVE THE SEA ROOM 52).
; On pass: ACTIONS_REPORT_FRIENDLY_HARRIER_PASS. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HARRIERS_WAVE_AT_CARRIER_APPROACH:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AD4: verb, noun ($FF=wildcard)
    DW COND_AT_CARRIER_APPROACH,ACTIONS_REPORT_FRIENDLY_HARRIER_PASS

; Carrier room 53 and briefcase present/held/worn selects success messages. Final observed step 112: briefcase 23 held ($FE), jacket 48 left in helicopter, victory text displayed. Static predicate corroborated by observed successful ending.
; Auto rule 35 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 53 (AIRCRAFT CARRIER); object 23 (BRIEFCASE) is in the room, held
; or worn.
; On pass: ACTIONS_CARRIER_MISSION_SUCCESS. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CARRIER_SUCCESS_WITH_BRIEFCASE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7ADA: verb, noun ($FF=wildcard)
    DW COND_CARRIER_HAS_BRIEFCASE,ACTIONS_CARRIER_MISSION_SUCCESS

; The loose plans satisfy the mission once the briefcase success rule has been skipped. The case-opening narration is omitted.
; Auto rule 36 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 53 (AIRCRAFT CARRIER); object 24 (SECRET PLANS) is in the room,
; held or worn.
; On pass: ACTIONS_CARRIER_SUCCESS_WITH_LOOSE_PLANS. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CARRIER_SUCCESS_WITH_LOOSE_PLANS:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AE0: verb, noun ($FF=wildcard)
    DW COND_CARRIER_HAS_LOOSE_PLANS,ACTIONS_CARRIER_SUCCESS_WITH_LOOSE_PLANS

; Failure at the carrier. Earlier terminal success rules have already tested both objects, so reaching this rule implies that neither is accessible.
; Auto rule 37 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 53 (AIRCRAFT CARRIER); object 23 (BRIEFCASE) is absent from room
; and inventory.
; On pass: ACTIONS_CARRIER_MISSION_FAILED. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CARRIER_MISSION_FAILED:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AE6: verb, noun ($FF=wildcard)
    DW COND_CARRIER_BRIEFCASE_ABSENT,ACTIONS_CARRIER_MISSION_FAILED

; Same failure actions as $7AE6. For stable state in room 53 the earlier briefcase-present and briefcase-absent tests are complementary and both selected lists end the game, so this later rule is shadowed.
; Auto rule 38 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 53 (AIRCRAFT CARRIER); object 24 (SECRET PLANS) is absent from
; room and inventory.
; On pass: ACTIONS_CARRIER_MISSION_FAILED. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CARRIER_PLANS_ABSENT_REDUNDANT:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AEC: verb, noun ($FF=wildcard)
    DW COND_CARRIER_LOOSE_PLANS_ABSENT,ACTIONS_CARRIER_MISSION_FAILED

; Entry to room 49 triggers the gunfire ending immediately, regardless of disguise or inventory.
; Auto rule 39 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 49 (AIR ABOVE AN ANTI AIRCRAFT GUN).
; On pass: ACTIONS_ANTI_AIRCRAFT_FIRE_ENDING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_FATAL_ANTI_AIRCRAFT_FIRE:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AF2: verb, noun ($FF=wildcard)
    DW COND_IN_ABOVE_AA_GUN,ACTIONS_ANTI_AIRCRAFT_FIRE_ENDING

; Tests the same room and flag as $7A32. That earlier rule prompts and exits, and every intervening automatic action list also leaves the scan.
; Auto rule 40 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
; On pass: ACTIONS_AUTOMATIC_BOAT_DRIFT_ENDING. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_BOAT_DRIFT_ENDING_SHADOWED:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AF8: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET_AT_7BD6,ACTIONS_AUTOMATIC_BOAT_DRIFT_ENDING

; Any entry to room 19 reaches the terminal response. The rule does not test the torch or legacy darkness state.
; Auto rule 41 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 19 (ROCK CELL).
; On pass: ACTIONS_END_GAME_IN_ROCK_CELL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ROCK_CELL_DEAD_END:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7AFE: verb, noun ($FF=wildcard)
    DW COND_IN_ROCK_CELL,ACTIONS_END_GAME_IN_ROCK_CELL

; Late office fallback. Clear the safe prompt flag and ask for input if earlier automatic rules have not ended the scan.
; Auto rule 42 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 42 (OFFICE).
; On pass: ACTIONS_RESET_SAFE_PROMPT_FALLBACK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_OFFICE_PROMPT_FALLBACK:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7B04: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE,ACTIONS_RESET_SAFE_PROMPT_FALLBACK

; Late waiting-room fallback. Clear the safe prompt flag and ask for input.
; Auto rule 43 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 40 (WAITING ROOM).
; On pass: ACTIONS_RESET_SAFE_PROMPT_FALLBACK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_WAITING_ROOM_PROMPT_FALLBACK:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7B0A: verb, noun ($FF=wildcard)
    DW COND_IN_WAITING_ROOM,ACTIONS_RESET_SAFE_PROMPT_FALLBACK

; If automatic processing sees counter zero with a combination pending in room 41, close the attempt and report that the safe has not opened.
; Auto rule 44 of 45: Automatic event (wildcard command).
; Requires ALL: current room is 41 (SAFE ROOM); variable 13 (SAFE_COMBINATION_PENDING) is nonzero;
; variable 4 (TURN_EVENT_COUNTER) is zero.
; On pass: ACTIONS_EXPIRE_SAFE_COMBINATION_ATTEMPT. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SAFE_COMBINATION_ATTEMPT_EXPIRED:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7B10: verb, noun ($FF=wildcard)
    DW COND_SAFE_COMBINATION_ATTEMPT_EXPIRED,ACTIONS_EXPIRE_SAFE_COMBINATION_ATTEMPT

; Game rule decoded from the ordered rule table.
; Auto rule 45 of 45: Automatic event (wildcard command).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_FINISH_LIST_INCREMENT_COUNTER_AND_PROMPT_FOR_7C60. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_AUTO_ALWAYS_7B16:
    DB RULE_ANY_TOKEN,RULE_ANY_TOKEN ; 7B16: verb, noun ($FF=wildcard)
    DW COND_ALWAYS,ACTIONS_FINISH_LIST_INCREMENT_COUNTER_AND_PROMPT_FOR_7C60

; Room 0 and variable 4 equals 10. MCP: counter reaches 10 at ninth LOOK prompt; tenth LOOK triggers crash. Shares first byte with automatic-rule zero terminator. Tests: current room is 0 (AIRCRAFT); variable 4 (TURN_EVENT_COUNTER) equals 10.
COND_AIRCRAFT_TIMEOUT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 7B1C: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$0A ; 7B1E: CHK_VARIABLE
    DB RULE_LIST_END ; 7B21: end conditions

; Print message 9 (plane crashed into forest), then ACT_END_GAME. MCP verified crash and retry prompt after tenth LOOK.
; Actions:
; 1. Print message 9: "THE PLANE HAS CRASHED INTO THE FOREST / AND YOU HAVE DIED IN THE WRECKAGE /
; ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A0E.
ACTIONS_AIRCRAFT_CRASH:
    DB ACT_OP_MESSAGE,MSG_ID_AIRCRAFT_CRASHES_INTO_FOREST ; 7B22: ACT_MESSAGE - Print message 9: "THE PLANE HAS CRASHED INTO THE FOREST / AND YOU HAVE DIED IN
    ; THE WRECKAGE / ".
    DB ACT_OP_END_GAME ; 7B24: ACT_END_GAME - End current game at retry flow (used for success and death).

; Room 58 and counter equals 5. Fourth LOOK after safe exit leaves 5 at the next prompt. Fifth LOOK returns to automatic rules and triggers the fall. Tests: current room is 58 (MID AIR); variable 4 (TURN_EVENT_COUNTER) equals 5.
COND_MID_AIR_TIMEOUT:
    DB COND_OP_ROOM,ROOM_ID_MID_AIR ; 7B25: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$05 ; 7B27: CHK_VARIABLE
    DB RULE_LIST_END ; 7B2A: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 25 (GUARDED CLEARING); object 5 (GUARD) is in the room, held or worn.
COND_IN_GUARDED_CLEARING_GUARD_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_CLEARING ; 7B2B: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_GUARD ; 7B2D: CHK_HERE
    DB RULE_LIST_END ; 7B2F: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 26 (GUARDS HUT); object 5 (GUARD) is in the room, held or worn.
COND_IN_GUARDS_HUT_GUARD_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_HUT ; 7B30: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_GUARD ; 7B32: CHK_HERE
    DB RULE_LIST_END ; 7B34: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 26 (GUARDS HUT).
COND_IN_GUARDS_HUT:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_HUT ; 7B35: CHK_ROOM
    DB RULE_LIST_END ; 7B37: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 55 (RIVER COVE); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
COND_IN_RIVER_COVE_BOAT_JOURNEY_ACTIVE_SET:
    DB COND_OP_ROOM,ROOM_ID_RIVER_COVE ; 7B38: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BOAT_JOURNEY_ACTIVE ; 7B3A: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B3C: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET:
    DB COND_OP_ROOM,ROOM_ID_RIVER_BANK ; 7B3D: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BOAT_JOURNEY_ACTIVE ; 7B3F: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B41: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 7 (STITCHED SWAMP).
COND_IN_STITCHED_SWAMP:
    DB COND_OP_ROOM,ROOM_ID_STITCHED_SWAMP ; 7B42: CHK_ROOM
    DB RULE_LIST_END ; 7B44: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 9 (MARSH LAND).
COND_IN_MARSH_LAND:
    DB COND_OP_ROOM,ROOM_ID_MARSH_LAND ; 7B45: CHK_ROOM
    DB RULE_LIST_END ; 7B47: end conditions

; Test current room 8 and counter 8 when automatic rules run, after any movement. Tests: current room is 8 (SINKING SWAMP ROOM 8); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_8:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_08 ; 7B48: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B4A: CHK_VARIABLE
    DB RULE_LIST_END ; 7B4D: end conditions

; Test current room 10 and counter 8 when automatic rules run, after any movement. Tests: current room is 10 (SINKING SWAMP ROOM 10); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_10:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_10 ; 7B4E: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B50: CHK_VARIABLE
    DB RULE_LIST_END ; 7B53: end conditions

; Test current room 11 and counter 8 when automatic rules run, after any movement. Tests: current room is 11 (SINKING SWAMP ROOM 11); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_11:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_11 ; 7B54: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B56: CHK_VARIABLE
    DB RULE_LIST_END ; 7B59: end conditions

; Test current room 12 and counter 8 when automatic rules run, after any movement. Tests: current room is 12 (SINKING SWAMP ROOM 12); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_12:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_12 ; 7B5A: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B5C: CHK_VARIABLE
    DB RULE_LIST_END ; 7B5F: end conditions

; Test current room 13 and counter 8 when automatic rules run, after any movement. MCP reached a prompt in this room with counter 8 and escaped west on the next command. Tests: current room is 13 (SINKING SWAMP ROOM 13); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_13:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_13 ; 7B60: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B62: CHK_VARIABLE
    DB RULE_LIST_END ; 7B65: end conditions

; Test current room 14 and counter 8 when automatic rules run, after any movement. MCP confirmed drowning when moving east into this room from room 13 with counter 8. Tests: current room is 14 (SINKING SWAMP ROOM 14); variable 4 (TURN_EVENT_COUNTER) equals 8.
COND_SINKING_DEADLINE_IN_SWAMP_14:
    DB COND_OP_ROOM,ROOM_ID_SINKING_SWAMP_14 ; 7B66: CHK_ROOM
    DB COND_OP_VARIABLE,VAR_ID_TURN_EVENT_COUNTER,$08 ; 7B68: CHK_VARIABLE
    DB RULE_LIST_END ; 7B6B: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is nonzero.
COND_IN_TRUCK_ENGINE_RUNNING_SET:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 7B6C: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TRUCK_ENGINE_RUNNING ; 7B6E: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B70: end conditions

; Condition bytecode referenced by rule table. Tests: object 36 (ROPE ATTACHED TO TRUCK) is in the room, held or worn; object 22 (ROPE ATTACHED TO A ROCK) is in the room, held or worn.
COND_ROPE_ON_TRUCK_ACCESSIBLE_ROPE_ON_ROCK_ACCESSIBLE:
    DB COND_OP_HERE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK ; 7B71: CHK_HERE
    DB COND_OP_HERE,OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK ; 7B73: CHK_HERE
    DB RULE_LIST_END ; 7B75: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is nonzero.
COND_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_SET:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 7B76: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TUNNEL_ROCK_CLEARED ; 7B78: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B7A: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 35 (ROCKY SLOPE 35); variable 10 (TANK_DIVERTED_TO_LANDING) is zero.
COND_IN_ROCKY_SLOPE_35_TANK_DIVERTED_TO_LANDING_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_ROCKY_SLOPE_35 ; 7B7B: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_TANK_DIVERTED_TO_LANDING ; 7B7D: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 7B7F: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 36 (GUARDED RAVINE); variable 10 (TANK_DIVERTED_TO_LANDING) is zero.
COND_IN_GUARDED_RAVINE_TANK_DIVERTED_TO_LANDING_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_RAVINE ; 7B80: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_TANK_DIVERTED_TO_LANDING ; 7B82: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 7B84: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 41 (SAFE ROOM); variable 12 (SAFE_PROMPT_HANDLED) is zero.
COND_IN_SAFE_ROOM_SAFE_PROMPT_HANDLED_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_SAFE_ROOM ; 7B85: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_SAFE_PROMPT_HANDLED ; 7B87: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 7B89: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 42 (OFFICE); variable 12 (SAFE_PROMPT_HANDLED) is nonzero.
COND_IN_OFFICE_SAFE_PROMPT_HANDLED_SET:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 7B8A: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_SAFE_PROMPT_HANDLED ; 7B8C: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B8E: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 40 (WAITING ROOM); variable 12 (SAFE_PROMPT_HANDLED) is nonzero.
COND_IN_WAITING_ROOM_SAFE_PROMPT_HANDLED_SET:
    DB COND_OP_ROOM,ROOM_ID_WAITING_ROOM ; 7B8F: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_SAFE_PROMPT_HANDLED ; 7B91: CHK_FLAG_SET
    DB RULE_LIST_END ; 7B93: end conditions

; First office reaction: variable 14 is clear. Tests: current room is 42 (OFFICE); variable 14 (COLONEL_REACTION_SHOWN) is zero.
COND_OFFICE_COLONEL_REACTION_PENDING:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 7B94: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_COLONEL_REACTION_SHOWN ; 7B96: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 7B98: end conditions

; The reaction latch is set and the live colonel object is accessible. Tests: current room is 42 (OFFICE); variable 14 (COLONEL_REACTION_SHOWN) is nonzero; object 26 (COLONEL WORKING) is in the room, held or worn.
COND_OFFICE_COLONEL_REACTED_AND_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 7B99: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_COLONEL_REACTION_SHOWN ; 7B9B: CHK_FLAG_SET
    DB COND_OP_HERE,OBJECT_ID_COLONEL_WORKING ; 7B9D: CHK_HERE
    DB RULE_LIST_END ; 7B9F: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 44 (GUARDS ROOM); object 48 (COLONELS JACKET) is worn.
COND_IN_GUARDS_ROOM_COLONELS_JACKET_WORN:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_ROOM ; 7BA0: CHK_ROOM
    DB COND_OP_WORN,OBJECT_ID_COLONELS_JACKET ; 7BA2: CHK_WORN
    DB RULE_LIST_END ; 7BA4: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 44 (GUARDS ROOM).
COND_IN_GUARDS_ROOM:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_ROOM ; 7BA5: CHK_ROOM
    DB RULE_LIST_END ; 7BA7: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 45 (OPERATING ROOM); object 48 (COLONELS JACKET) is worn.
COND_IN_OPERATING_ROOM_COLONELS_JACKET_WORN:
    DB COND_OP_ROOM,ROOM_ID_OPERATING_ROOM ; 7BA8: CHK_ROOM
    DB COND_OP_WORN,OBJECT_ID_COLONELS_JACKET ; 7BAA: CHK_WORN
    DB RULE_LIST_END ; 7BAC: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 44 (GUARDS ROOM).
COND_IN_GUARDS_ROOM_AT_7BAD:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_ROOM ; 7BAD: CHK_ROOM
    DB RULE_LIST_END ; 7BAF: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 48 (AIR ABOVE VOLCANO).
COND_IN_AIR_ABOVE_VOLCANO:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_VOLCANO ; 7BB0: CHK_ROOM
    DB RULE_LIST_END ; 7BB2: end conditions

; Room 52 with object 48 at location $FD. Tests: current room is 52 (AIR ABOVE THE SEA ROOM 52); object 48 (COLONELS JACKET) is worn.
COND_CARRIER_APPROACH_WITH_JACKET_WORN:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_THE_SEA_52 ; 7BB3: CHK_ROOM
    DB COND_OP_WORN,OBJECT_ID_COLONELS_JACKET ; 7BB5: CHK_WORN
    DB RULE_LIST_END ; 7BB7: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 54 (THICK CLOUD AND ARE LOST).
COND_IN_THICK_CLOUD_ARE_LOST:
    DB COND_OP_ROOM,ROOM_ID_THICK_CLOUD_AND_ARE_LOST ; 7BB8: CHK_ROOM
    DB RULE_LIST_END ; 7BBA: end conditions

; Specific sea room 52. Other sea rooms share the description but do not match this test. Tests: current room is 52 (AIR ABOVE THE SEA ROOM 52).
COND_AT_CARRIER_APPROACH:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_THE_SEA_52 ; 7BBB: CHK_ROOM
    DB RULE_LIST_END ; 7BBD: end conditions

; CHK_ROOM 53, CHK_HERE 23. Final observed state passes; this checks item presence, not a dedicated mission-complete flag. Tests: current room is 53 (AIRCRAFT CARRIER); object 23 (BRIEFCASE) is in the room, held or worn.
COND_CARRIER_HAS_BRIEFCASE:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_CARRIER ; 7BBE: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_BRIEFCASE ; 7BC0: CHK_HERE
    DB RULE_LIST_END ; 7BC2: end conditions

; Room 53 and loose plans object 24 accessible. Tests: current room is 53 (AIRCRAFT CARRIER); object 24 (SECRET PLANS) is in the room, held or worn.
COND_CARRIER_HAS_LOOSE_PLANS:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_CARRIER ; 7BC3: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_SECRET_PLANS ; 7BC5: CHK_HERE
    DB RULE_LIST_END ; 7BC7: end conditions

; Room 53 and briefcase away. The preceding rows supply the additional fact that the loose plans were not accessible. Tests: current room is 53 (AIRCRAFT CARRIER); object 23 (BRIEFCASE) is absent from room and inventory.
COND_CARRIER_BRIEFCASE_ABSENT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_CARRIER ; 7BC8: CHK_ROOM
    DB COND_OP_AWAY,OBJECT_ID_BRIEFCASE ; 7BCA: CHK_AWAY
    DB RULE_LIST_END ; 7BCC: end conditions

; Room 53 and loose plans away. The rule referencing this test is shadowed by earlier carrier rows. Tests: current room is 53 (AIRCRAFT CARRIER); object 24 (SECRET PLANS) is absent from room and inventory.
COND_CARRIER_LOOSE_PLANS_ABSENT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_CARRIER ; 7BCD: CHK_ROOM
    DB COND_OP_AWAY,OBJECT_ID_SECRET_PLANS ; 7BCF: CHK_AWAY
    DB RULE_LIST_END ; 7BD1: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 49 (AIR ABOVE AN ANTI AIRCRAFT GUN).
COND_IN_ABOVE_AA_GUN:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_AN_ANTI_AIRCRAFT_GUN ; 7BD2: CHK_ROOM
    DB RULE_LIST_END ; 7BD4: end conditions

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS:
    DB RULE_LIST_END ; 7BD5: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET_AT_7BD6:
    DB COND_OP_ROOM,ROOM_ID_RIVER_BANK ; 7BD6: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BOAT_JOURNEY_ACTIVE ; 7BD8: CHK_FLAG_SET
    DB RULE_LIST_END ; 7BDA: end conditions

; Print the downstream patrol ending. Referenced by the shadowed automatic row at $7AF8.
; Actions:
; 1. Print message 23: "YOU FLOAT DOWNSTREAM INTO THE SEA WHERE A PATROLLING HELICOPTER SHOOTS YOU
; / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7AF8.
ACTIONS_AUTOMATIC_BOAT_DRIFT_ENDING:
    DB ACT_OP_MESSAGE,MSG_ID_DOWNSTREAM_HELICOPTER_ENDING ; 7BDB: ACT_MESSAGE - Print message 23: "YOU FLOAT DOWNSTREAM INTO THE SEA WHERE A PATROLLING
    ; HELICOPTER SHOOTS YOU / ".
    DB ACT_OP_END_GAME ; 7BDD: ACT_END_GAME - End current game at retry flow (used for success and death).

; Condition bytecode referenced by rule table. Tests: current room is 40 (WAITING ROOM).
COND_IN_WAITING_ROOM:
    DB COND_OP_ROOM,ROOM_ID_WAITING_ROOM ; 7BDE: CHK_ROOM
    DB RULE_LIST_END ; 7BE0: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 42 (OFFICE).
COND_IN_OFFICE:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 7BE1: CHK_ROOM
    DB RULE_LIST_END ; 7BE3: end conditions

; Later copy of the reset-and-prompt sequence at $7C1A.
; Actions:
; 1. Set variable 12 (SAFE_PROMPT_HANDLED) to 0 ($00).
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7B04, $7B0A.
ACTIONS_RESET_SAFE_PROMPT_FALLBACK:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 7BE4: ACT_CLEAR_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 0 ($00).
    DB ACT_OP_TELL ; 7BE6: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print message 2, then ACT_END_GAME. The unsafe aircraft exit separately uses the same message and ending opcode.
; Actions:
; 1. Print message 2: "YOU PLUNGE THROUGH THE AIR AND  / LAND,MAKING A LARGE RED MESS.YOU / ARE
; DEAD! / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A14.
ACTIONS_FATAL_FALL:
    DB ACT_OP_MESSAGE,MSG_ID_FATAL_FALL_WITHOUT_PARACHUTE ; 7BE7: ACT_MESSAGE - Print message 2: "YOU PLUNGE THROUGH THE AIR AND  / LAND,MAKING A LARGE RED
    ; MESS.YOU / ARE DEAD! / ".
    DB ACT_OP_END_GAME ; 7BE9: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 12: "THE GUARD IS PATROLING TO THE   / SOUTH / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A1A.
ACTIONS_SAY_THE_GUARD_IS_PATROLING_TO_THE_SOUTH_7BEA:
    DB ACT_OP_MESSAGE,MSG_ID_GUARD_PATROLS_TO_SOUTH ; 7BEA: ACT_MESSAGE - Print message 12: "THE GUARD IS PATROLING TO THE   / SOUTH / ".
    DB ACT_OP_TELL ; 7BEC: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 13: "THE GUARD HAS FOLLOWED AND SHOT YOU / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A20.
ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_7BED:
    DB ACT_OP_MESSAGE,MSG_ID_GUARD_FOLLOWS_AND_SHOOTS ; 7BED: ACT_MESSAGE - Print message 13: "THE GUARD HAS FOLLOWED AND SHOT YOU / ".
    DB ACT_OP_END_GAME ; 7BEF: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 16: "".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A26.
ACTIONS_PRINT_BLANK_MESSAGE_16_7BF0:
    DB ACT_OP_MESSAGE,MSG_ID_EMPTY ; 7BF0: ACT_MESSAGE - Print message 16: "".
    DB ACT_OP_TELL ; 7BF2: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the cove question and prompt for input.
; Actions:
; 1. Print message 19: "DO YOU WANT TO PUSH OFF? / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A2C.
ACTIONS_ASK_TO_PUSH_OFF_IN_BOAT:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_TO_PUSH_OFF ; 7BF3: ACT_MESSAGE - Print message 19: "DO YOU WANT TO PUSH OFF? / ".
    DB ACT_OP_TELL ; 7BF5: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the river-bank question and prompt for input.
; Actions:
; 1. Print message 21: "DO YOU WANT TO GET OUT / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A32.
ACTIONS_ASK_TO_LEAVE_BOAT_AT_BANK:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_TO_GET_OUT_OF_BOAT ; 7BF6: ACT_MESSAGE - Print message 21: "DO YOU WANT TO GET OUT / ".
    DB ACT_OP_TELL ; 7BF8: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Clear variable 4 and prompt. ACT_TELL immediately advances it to one.
; Actions:
; 1. Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A38.
ACTIONS_RESET_SINKING_COUNTER_IN_STITCHED_SWAMP:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_TURN_EVENT_COUNTER ; 7BF9: ACT_CLEAR_FLAG - Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
    DB ACT_OP_TELL ; 7BFB: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Same counter reset and prompt sequence as $7BF9.
; Actions:
; 1. Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A3E.
ACTIONS_RESET_SINKING_COUNTER_ON_MARSH_LAND:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_TURN_EVENT_COUNTER ; 7BFC: ACT_CLEAR_FLAG - Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
    DB ACT_OP_TELL ; 7BFE: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print message 24 and enter the retry flow. Shared by all six sinking rooms.
; Actions:
; 1. Print message 24: "YOU HAVE SUNK UP TO YOUR NECK IN / THE SWAMP AND SLOWLY DROWN / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A44, $7A4A, $7A50, $7A56, $7A5C, $7A62.
ACTIONS_SWAMP_DROWNING_ENDING:
    DB ACT_OP_MESSAGE,MSG_ID_SWAMP_DROWNING ; 7BFF: ACT_MESSAGE - Print message 24: "YOU HAVE SUNK UP TO YOUR NECK IN / THE SWAMP AND SLOWLY DROWN
    ; / ".
    DB ACT_OP_END_GAME ; 7C01: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 34: "I CAN HEAR THE ENGINE TURNING / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A68.
ACTIONS_SAY_I_CAN_HEAR_THE_ENGINE_TURNING_7C02:
    DB ACT_OP_MESSAGE,MSG_ID_TRUCK_ENGINE_AUDIBLE ; 7C02: ACT_MESSAGE - Print message 34: "I CAN HEAR THE ENGINE TURNING / ".
    DB ACT_OP_TELL ; 7C04: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Replace both simultaneously accessible single attachment objects with the joined attachment and set the rope latch.
; Actions:
; 1. Make object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) nonexistent ($FC).
; 2. Make object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) nonexistent ($FC).
; 3. Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
; 4. Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
; 5. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A6E.
ACTIONS_MERGE_SEPARATE_ROPE_ATTACHMENTS:
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK ; 7C05: ACT_DESTROY - Make object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) nonexistent ($FC).
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK ; 7C07: ACT_DESTROY - Make object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK_AND_ROCK ; 7C09: ACT_CREATE - Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_ROCK_TRUCK_ROPE_CONNECTED ; 7C0B: ACT_SET_FLAG - Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
    DB ACT_OP_TELL ; 7C0D: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 40: "TO THE SOUTH THERE IS A TUNNEL / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A74.
ACTIONS_SAY_TO_THE_SOUTH_THERE_IS_A_TUNNEL_7C0E:
    DB ACT_OP_MESSAGE,MSG_ID_TUNNEL_TO_SOUTH ; 7C0E: ACT_MESSAGE - Print message 40: "TO THE SOUTH THERE IS A TUNNEL / ".
    DB ACT_OP_TELL ; 7C10: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 50: "TO THE SOUTH I SEE A PATROLLING TANK / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A7A.
ACTIONS_SAY_TO_THE_SOUTH_I_SEE_A_PATROLLING_TANK_7C11:
    DB ACT_OP_MESSAGE,MSG_ID_PATROLLING_TANK_TO_SOUTH ; 7C11: ACT_MESSAGE - Print message 50: "TO THE SOUTH I SEE A PATROLLING TANK / ".
    DB ACT_OP_TELL ; 7C13: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 51: "THE TANK HAS FIRED A SHELL THAT LANDS / UNDER YOU AND EXPLODES. / YOU ARE
; DEAD / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A80.
ACTIONS_SAY_THE_TANK_HAS_FIRED_A_SHELL_THAT_LANDS_UNDER_7C14:
    DB ACT_OP_MESSAGE,MSG_ID_TANK_SHELL_ENDING ; 7C14: ACT_MESSAGE - Print message 51: "THE TANK HAS FIRED A SHELL THAT LANDS / UNDER YOU AND
    ; EXPLODES. / YOU ARE DEAD / ".
    DB ACT_OP_END_GAME ; 7C16: ACT_END_GAME - End current game at retry flow (used for success and death).

; Offer a four-figure combination attempt and read the reply.
; Actions:
; 1. Print message 53: "DO YOU WANT TO ENTER A FOUR FIGURE / COMBINATION / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A86.
ACTIONS_ASK_FOR_SAFE_COMBINATION:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_TO_ENTER_SAFE_COMBINATION ; 7C17: ACT_MESSAGE - Print message 53: "DO YOU WANT TO ENTER A FOUR FIGURE / COMBINATION / ".
    DB ACT_OP_TELL ; 7C19: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Re-enable the offer by clearing SAFE_PROMPT_HANDLED outside the safe room. SAFE_COMBINATION_PENDING survives this reset.
; Actions:
; 1. Set variable 12 (SAFE_PROMPT_HANDLED) to 0 ($00).
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A8C, $7A92.
ACTIONS_RESET_SAFE_PROMPT:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 7C1A: ACT_CLEAR_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 0 ($00).
    DB ACT_OP_TELL ; 7C1C: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Sets the reaction latch independently of the live colonel's object location.
; Actions:
; 1. Print message 58: "HE LOOKS UP IN SURPRISE / ".
; 2. Set variable 14 (COLONEL_REACTION_SHOWN) to 255 ($FF).
; 3. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7A98.
ACTIONS_SHOW_COLONEL_SURPRISE:
    DB ACT_OP_MESSAGE,MSG_ID_COLONEL_LOOKS_UP_IN_SURPRISE ; 7C1D: ACT_MESSAGE - Print message 58: "HE LOOKS UP IN SURPRISE / ".
    DB ACT_OP_SET_FLAG,VAR_ID_COLONEL_REACTION_SHOWN ; 7C1F: ACT_SET_FLAG - Set variable 14 (COLONEL_REACTION_SHOWN) to 255 ($FF).
    DB ACT_OP_TELL ; 7C21: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the colonel's pistol attack and enter the retry flow.
; Actions:
; 1. Print message 59: "THE COLONEL HAS PULLED A PISTOL FROM / HIS JACKET AND SHOT YOU / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7A9E.
ACTIONS_COLONEL_SHOOTS_PLAYER:
    DB ACT_OP_MESSAGE,MSG_ID_COLONEL_SHOOTS_PLAYER ; 7C22: ACT_MESSAGE - Print message 59: "THE COLONEL HAS PULLED A PISTOL FROM / HIS JACKET AND SHOT
    ; YOU / ".
    DB ACT_OP_END_GAME ; 7C24: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print the salute and prompt, skipping later room-44 rows.
; Actions:
; 1. Print message 62: "HE STANDS UP AND SALUTES YOU / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7AA4.
ACTIONS_GUARD_SALUTES_DISGUISE:
    DB ACT_OP_MESSAGE,MSG_ID_NPC_SALUTES_PLAYER ; 7C25: ACT_MESSAGE - Print message 62: "HE STANDS UP AND SALUTES YOU / ".
    DB ACT_OP_TELL ; 7C27: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the guard's shot and enter the retry flow.
; Actions:
; 1. Print message 61: "THE GUARD SPINS AROUND AND SHOOTS YOU / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7AAA.
ACTIONS_GUARD_SHOOTS_WITHOUT_DISGUISE:
    DB ACT_OP_MESSAGE,MSG_ID_GUARD_SHOOTS_PLAYER ; 7C28: ACT_MESSAGE - Print message 61: "THE GUARD SPINS AROUND AND SHOOTS YOU / ".
    DB ACT_OP_END_GAME ; 7C2A: ACT_END_GAME - End current game at retry flow (used for success and death).

; Report the escape and remove the live operator object.
; Actions:
; 1. Print message 64: "THE OPERATOR RUSHES FOR THE DOOR / AND ESCAPES / ".
; 2. Make object 28 (OBJECT_FLIGHT_OPERATOR) nonexistent ($FC).
; 3. Set variable 16 (FLIGHT_OPERATOR_REMOVED) to 255 ($FF).
; 4. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7ABC.
ACTIONS_REMOVE_ESCAPING_FLIGHT_OPERATOR:
    DB ACT_OP_MESSAGE,MSG_ID_FLIGHT_OPERATOR_ESCAPES ; 7C2B: ACT_MESSAGE - Print message 64: "THE OPERATOR RUSHES FOR THE DOOR / AND ESCAPES / ".
    DB ACT_OP_DESTROY,OBJECT_ID_FLIGHT_OPERATOR ; 7C2D: ACT_DESTROY - Make object 28 (OBJECT_FLIGHT_OPERATOR) nonexistent ($FC).
    DB ACT_OP_SET_FLAG,VAR_ID_FLIGHT_OPERATOR_REMOVED ; 7C2F: ACT_SET_FLAG - Set variable 16 (FLIGHT_OPERATOR_REMOVED) to 255 ($FF).
    DB ACT_OP_TELL ; 7C31: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the operator's surprise and set the write-only latch in the decoded rules.
; Actions:
; 1. Print message 63: "THE FLIGHT OPERATOR LOOKS UP IN HORROR / ".
; 2. Set variable 15 (FLIGHT_OPERATOR_SURPRISE_SHOWN) to 255 ($FF).
; 3. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7AB6.
ACTIONS_SHOW_FLIGHT_OPERATOR_SURPRISE:
    DB ACT_OP_MESSAGE,MSG_ID_FLIGHT_OPERATOR_LOOKS_UP_IN_HORROR ; 7C32: ACT_MESSAGE - Print message 63: "THE FLIGHT OPERATOR LOOKS UP IN HORROR / ".
    DB ACT_OP_SET_FLAG,VAR_ID_FLIGHT_OPERATOR_SURPRISE_SHOWN ; 7C34: ACT_SET_FLAG - Set variable 15 (FLIGHT_OPERATOR_SURPRISE_SHOWN) to 255 ($FF).
    DB ACT_OP_TELL ; 7C36: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the salute and prompt before the later surprise row.
; Actions:
; 1. Print message 62: "HE STANDS UP AND SALUTES YOU / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7AB0.
ACTIONS_OPERATOR_SALUTES_DISGUISE:
    DB ACT_OP_MESSAGE,MSG_ID_NPC_SALUTES_PLAYER ; 7C37: ACT_MESSAGE - Print message 62: "HE STANDS UP AND SALUTES YOU / ".
    DB ACT_OP_TELL ; 7C39: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print message 67 and prompt. This sequence is selected above the volcano.
; Actions:
; 1. Print message 67: "IN THE DISTANCE TO THE SOUTH, THROUGH / THE CLOUD, YOU SEE AN AIRCRAFT
; CARRIER / ".
; 2. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7AC2.
ACTIONS_REPORT_CARRIER_SIGHTING:
    DB ACT_OP_MESSAGE,MSG_ID_CARRIER_SIGHTED_TO_SOUTH ; 7C3A: ACT_MESSAGE - Print message 67: "IN THE DISTANCE TO THE SOUTH, THROUGH / THE CLOUD, YOU SEE AN
    ; AIRCRAFT CARRIER / ".
    DB ACT_OP_TELL ; 7C3C: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Report carrier sighting and Harrier launch. A pilot waves and the jets turn back.
; Actions:
; 1. Print message 67: "IN THE DISTANCE TO THE SOUTH, THROUGH / THE CLOUD, YOU SEE AN AIRCRAFT
; CARRIER / ".
; 2. Print message 69: "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER / ".
; 3. Print message 70: "ONE OF THE PILOTS WAVES AND THEY RETURN TO THE CARRIER / ".
; 4. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7AD4.
ACTIONS_REPORT_FRIENDLY_HARRIER_PASS:
    DB ACT_OP_MESSAGE,MSG_ID_CARRIER_SIGHTED_TO_SOUTH ; 7C3D: ACT_MESSAGE - Print message 67: "IN THE DISTANCE TO THE SOUTH, THROUGH / THE CLOUD, YOU SEE AN
    ; AIRCRAFT CARRIER / ".
    DB ACT_OP_MESSAGE,MSG_ID_HARRIERS_LAUNCHED_FROM_CARRIER ; 7C3F: ACT_MESSAGE - Print message 69: "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER / ".
    DB ACT_OP_MESSAGE,MSG_ID_HARRIER_PILOT_WAVES ; 7C41: ACT_MESSAGE - Print message 70: "ONE OF THE PILOTS WAVES AND THEY RETURN TO THE CARRIER / ".
    DB ACT_OP_TELL ; 7C43: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Print the fuel-exhaustion narrative and enter the retry flow.
; Actions:
; 1. Print message 68: "YOU ARE LOST IN THICK CLOUD. YOUR / BLADES SLOW DOWN AS THE FUEL GAUGE /
; DROPSAND YOU PLUNGE TO THE GROUND DYING IN THE EXPLOSION / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7ACE.
ACTIONS_CRASH_AFTER_CLOUD_FUEL_EXHAUSTION:
    DB ACT_OP_MESSAGE,MSG_ID_HELICOPTER_LOST_IN_CLOUD ; 7C44: ACT_MESSAGE - Print message 68: "YOU ARE LOST IN THICK CLOUD. YOUR / BLADES SLOW DOWN AS THE
    ; FUEL GAUGE / DROPSAND YOU PLUNGE TO THE GROUND DYING IN THE EXPLOSION / ".
    DB ACT_OP_END_GAME ; 7C46: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print Harrier launch and missile strike, then enter the retry flow.
; Actions:
; 1. Print message 69: "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER / ".
; 2. Print message 71: "TO YOUR HORROR A BEAM OF FIRE / APPROACHES YOUR HELICOPTER. WITH / AN
; ENORMOUSE EXPLOSION THE MISSILE / DESTROYS YOU. YOU ARE DEAD / ".
; 3. End current game at retry flow (used for success and death).
; Referenced by rules: $7AC8.
ACTIONS_HARRIER_MISSILE_ENDING:
    DB ACT_OP_MESSAGE,MSG_ID_HARRIERS_LAUNCHED_FROM_CARRIER ; 7C47: ACT_MESSAGE - Print message 69: "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER / ".
    DB ACT_OP_MESSAGE,MSG_ID_HARRIER_MISSILE_ENDING ; 7C49: ACT_MESSAGE - Print message 71: "TO YOUR HORROR A BEAM OF FIRE / APPROACHES YOUR HELICOPTER.
    ; WITH / AN ENORMOUSE EXPLOSION THE MISSILE / DESTROYS YOU. YOU ARE DEAD / ".
    DB ACT_OP_END_GAME ; 7C4B: ACT_END_GAME - End current game at retry flow (used for success and death).

; Messages 72,73,74 then end-game action opcode 12. Successful ending and retry prompt observed; same ending handler is also used on death.
; Actions:
; 1. Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
; 2. Print message 73: "THE BRIEFCASE IS OPENED TO REVEAL / SECRET PLANS / ".
; 3. Print message 74: "THE SECRET PLANS ARE OF GREAT MILITARY / IMPORTANCE. WELL DONE ON YOUR
; SUCCESS / AND SKILL.".
; 4. End current game at retry flow (used for success and death).
; Referenced by rules: $7ADA.
ACTIONS_CARRIER_MISSION_SUCCESS:
    DB ACT_OP_MESSAGE,MSG_ID_CARRIER_DECK_CHEERING ; 7C4C: ACT_MESSAGE - Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
    DB ACT_OP_MESSAGE,MSG_ID_BRIEFCASE_REVEALS_SECRET_PLANS ; 7C4E: ACT_MESSAGE - Print message 73: "THE BRIEFCASE IS OPENED TO REVEAL / SECRET PLANS / ".
    DB ACT_OP_MESSAGE,MSG_ID_MISSION_SUCCESS ; 7C50: ACT_MESSAGE - Print message 74: "THE SECRET PLANS ARE OF GREAT MILITARY / IMPORTANCE. WELL
    ; DONE ON YOUR SUCCESS / AND SKILL.".
    DB ACT_OP_END_GAME ; 7C52: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print the welcome and mission success messages, then enter the retry flow.
; Actions:
; 1. Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
; 2. Print message 74: "THE SECRET PLANS ARE OF GREAT MILITARY / IMPORTANCE. WELL DONE ON YOUR
; SUCCESS / AND SKILL.".
; 3. End current game at retry flow (used for success and death).
; Referenced by rules: $7AE0.
ACTIONS_CARRIER_SUCCESS_WITH_LOOSE_PLANS:
    DB ACT_OP_MESSAGE,MSG_ID_CARRIER_DECK_CHEERING ; 7C53: ACT_MESSAGE - Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
    DB ACT_OP_MESSAGE,MSG_ID_MISSION_SUCCESS ; 7C55: ACT_MESSAGE - Print message 74: "THE SECRET PLANS ARE OF GREAT MILITARY / IMPORTANCE. WELL
    ; DONE ON YOUR SUCCESS / AND SKILL.".
    DB ACT_OP_END_GAME ; 7C57: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print the welcome and captain's failure messages, then enter the retry flow.
; Actions:
; 1. Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
; 2. Print message 75: "THE CAPTAIN WALKS UP AND INFORMS YOU / THAT YOU HAVE FAILED IN YOUR
; TASK,YOU / HAVE NOT SUCCEEDED IN YOUR ADVENTURE / BUT ONLY YOU CAN FIND OUT WHY / ".
; 3. End current game at retry flow (used for success and death).
; Referenced by rules: $7AE6, $7AEC.
ACTIONS_CARRIER_MISSION_FAILED:
    DB ACT_OP_MESSAGE,MSG_ID_CARRIER_DECK_CHEERING ; 7C58: ACT_MESSAGE - Print message 72: "THE DECK IS COVERED WITH CHEERING / SAILORS / ".
    DB ACT_OP_MESSAGE,MSG_ID_CAPTAIN_REPORTS_MISSION_FAILURE ; 7C5A: ACT_MESSAGE - Print message 75: "THE CAPTAIN WALKS UP AND INFORMS YOU / THAT YOU HAVE FAILED
    ; IN YOUR TASK,YOU / HAVE NOT SUCCEEDED IN YOUR ADVENTURE / BUT ONLY YOU CAN FIND OUT WHY / ".
    DB ACT_OP_END_GAME ; 7C5C: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print the gunfire and crash narrative, then enter the retry flow.
; Actions:
; 1. Print message 77: "THE ANTI AIRCRAFT GUN STARTS FIRING. / SUDDENLY YOUR WING BREAKS AND YOU /
; PLUNGE TO THE GROUND, DEAD / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7AF2.
ACTIONS_ANTI_AIRCRAFT_FIRE_ENDING:
    DB ACT_OP_MESSAGE,MSG_ID_ANTI_AIRCRAFT_GUN_ENDING ; 7C5D: ACT_MESSAGE - Print message 77: "THE ANTI AIRCRAFT GUN STARTS FIRING. / SUDDENLY YOUR WING
    ; BREAKS AND YOU / PLUNGE TO THE GROUND, DEAD / ".
    DB ACT_OP_END_GAME ; 7C5F: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7B16.
ACTIONS_FINISH_LIST_INCREMENT_COUNTER_AND_PROMPT_FOR_7C60:
    DB ACT_OP_TELL ; 7C60: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Condition bytecode referenced by rule table. Tests: current room is 19 (ROCK CELL).
COND_IN_ROCK_CELL:
    DB COND_OP_ROOM,ROOM_ID_ROCK_CELL ; 7C61: CHK_ROOM
    DB RULE_LIST_END ; 7C63: end conditions

; Print the no-way-out response and enter the retry flow.
; Actions:
; 1. Print message 97: "I AM AFRAID THERE IS NO WAY OUT OF HERE / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $7AFE.
ACTIONS_END_GAME_IN_ROCK_CELL:
    DB ACT_OP_MESSAGE,MSG_ID_ROCK_CELL_NO_WAY_OUT ; 7C64: ACT_MESSAGE - Print message 97: "I AM AFRAID THERE IS NO WAY OUT OF HERE / ".
    DB ACT_OP_END_GAME ; 7C66: ACT_END_GAME - End current game at retry flow (used for success and death).

; 98 little-endian slots including null slot 0; slots 1..97 point into message text.
MESSAGE_POINTERS:
    DW $0000                            ; 7C67: index $00
    DW MESSAGE_AIRCRAFT_DOOR_OPENS      ; 7C69: index $01
    DW MESSAGE_FATAL_FALL_WITHOUT_PARACHUTE ; 7C6B: index $02
    DW MESSAGE_CANNOT_MOVE_OR_SEE       ; 7C6D: index $03
    DW MESSAGE_OBJECT_TOO_BIG           ; 7C6F: index $04
    DW MESSAGE_AIRCRAFT_WRECKAGE_EXPLODES ; 7C71: index $05
    DW MESSAGE_FEEL_HIDDEN_STRING       ; 7C73: index $06
    DW MESSAGE_LUCKY_BEADS_FALL_OUT     ; 7C75: index $07
    DW MESSAGE_WOMAN_TRADES_BEADS_FOR_KNIFE ; 7C77: index $08
    DW MESSAGE_AIRCRAFT_CRASHES_INTO_FOREST ; 7C79: index $09
    DW MESSAGE_PARACHUTE_OPENS          ; 7C7B: index $0A
    DW MESSAGE_HUSBANDS_SPEAR_ENDING    ; 7C7D: index $0B
    DW MESSAGE_GUARD_PATROLS_TO_SOUTH   ; 7C7F: index $0C
    DW MESSAGE_GUARD_FOLLOWS_AND_SHOOTS ; 7C81: index $0D
    DW MESSAGE_ASK_ATTACK_TARGET        ; 7C83: index $0E
    DW MESSAGE_GUARD_DIES_AND_DROPS_EQUIPMENT ; 7C85: index $0F
    DW MESSAGE_EMPTY                    ; 7C87: index $10
    DW MESSAGE_GUARDS_HUT_GRAFFITI      ; 7C89: index $11
    DW MESSAGE_PLAYER_IN_BOAT           ; 7C8B: index $12
    DW MESSAGE_ASK_TO_PUSH_OFF          ; 7C8D: index $13
    DW MESSAGE_BOAT_DRIFTS_TO_HALT      ; 7C8F: index $14
    DW MESSAGE_ASK_TO_GET_OUT_OF_BOAT   ; 7C91: index $15
    DW MESSAGE_EMPTY_BOAT_FLOATS_DOWNSTREAM ; 7C93: index $16
    DW MESSAGE_DOWNSTREAM_HELICOPTER_ENDING ; 7C95: index $17
    DW MESSAGE_SWAMP_DROWNING           ; 7C97: index $18
    DW MESSAGE_LEDGE_TOO_HIGH           ; 7C99: index $19
    DW MESSAGE_ERODED_BANK_UNSAFE_CROSSING ; 7C9B: index $1A
    DW MESSAGE_BRANCH_STUCK_IN_MUD      ; 7C9D: index $1B
    DW MESSAGE_BRANCH_FORMS_BRIDGE      ; 7C9F: index $1C
    DW MESSAGE_BRIDGE_WOBBLY_BUT_SAFE   ; 7CA1: index $1D
    DW MESSAGE_SAFE_TUMBLE_DOWN_ROCK_FACE ; 7CA3: index $1E
    DW MESSAGE_ROCK_TOO_STEEP           ; 7CA5: index $1F
    DW MESSAGE_TRUCK_ENGINE_STARTS      ; 7CA7: index $20
    DW MESSAGE_TRUCK_ENGINE_STOPS       ; 7CA9: index $21
    DW MESSAGE_TRUCK_ENGINE_AUDIBLE     ; 7CAB: index $22
    DW MESSAGE_MATCH_LIGHTS_AND_DIES    ; 7CAD: index $23
    DW MESSAGE_ASK_ROPE_ATTACHMENT_TARGET ; 7CAF: index $24
    DW MESSAGE_UNPOWERED_PEDAL_MOVES    ; 7CB1: index $25
    DW MESSAGE_TRUCK_MOVES_WITHOUT_ROPE ; 7CB3: index $26
    DW MESSAGE_TRUCK_PULLS_ROCK_AWAY    ; 7CB5: index $27
    DW MESSAGE_TUNNEL_TO_SOUTH          ; 7CB7: index $28
    DW MESSAGE_WALKED_INTO_TUNNEL_ROCK  ; 7CB9: index $29
    DW MESSAGE_TUNNEL_DARK_AND_DAMP     ; 7CBB: index $2A
    DW MESSAGE_SIGN_DANGER_BELOW        ; 7CBD: index $2B
    DW MESSAGE_CONTROL_SWITCH_CLICKS    ; 7CBF: index $2C
    DW MESSAGE_LANDING_BULB_BREAKS      ; 7CC1: index $2D
    DW MESSAGE_ASK_TARGET_CONTAINER     ; 7CC3: index $2E
    DW MESSAGE_LANDING_BULB_IN_WAY      ; 7CC5: index $2F
    DW MESSAGE_LANDING_LIGHT_EXPLOSION_ENDING ; 7CC7: index $30
    DW MESSAGE_TANK_DIVERTED_BY_EXPLOSION ; 7CC9: index $31
    DW MESSAGE_PATROLLING_TANK_TO_SOUTH ; 7CCB: index $32
    DW MESSAGE_TANK_SHELL_ENDING        ; 7CCD: index $33
    DW MESSAGE_PLATFORM_DOOR_SLIDES_OPEN ; 7CCF: index $34
    DW MESSAGE_ASK_TO_ENTER_SAFE_COMBINATION ; 7CD1: index $35
    DW MESSAGE_ASK_FOR_FOUR_SAFE_DIGITS ; 7CD3: index $36
    DW MESSAGE_SAFE_DOOR_OPENS          ; 7CD5: index $37
    DW MESSAGE_SAFE_STAYS_CLOSED        ; 7CD7: index $38
    DW MESSAGE_PLANS_DESCRIBE_INVASION  ; 7CD9: index $39
    DW MESSAGE_COLONEL_LOOKS_UP_IN_SURPRISE ; 7CDB: index $3A
    DW MESSAGE_COLONEL_SHOOTS_PLAYER    ; 7CDD: index $3B
    DW MESSAGE_TARGET_FALLS_DYING       ; 7CDF: index $3C
    DW MESSAGE_GUARD_SHOOTS_PLAYER      ; 7CE1: index $3D
    DW MESSAGE_NPC_SALUTES_PLAYER       ; 7CE3: index $3E
    DW MESSAGE_FLIGHT_OPERATOR_LOOKS_UP_IN_HORROR ; 7CE5: index $3F
    DW MESSAGE_FLIGHT_OPERATOR_ESCAPES  ; 7CE7: index $40
    DW MESSAGE_HELICOPTER_CRASHES_INTO_CEILING ; 7CE9: index $41
    DW MESSAGE_HELICOPTER_TAKES_OFF_AS_CEILING_OPENS ; 7CEB: index $42
    DW MESSAGE_CARRIER_SIGHTED_TO_SOUTH ; 7CED: index $43
    DW MESSAGE_HELICOPTER_LOST_IN_CLOUD ; 7CEF: index $44
    DW MESSAGE_HARRIERS_LAUNCHED_FROM_CARRIER ; 7CF1: index $45
    DW MESSAGE_HARRIER_PILOT_WAVES      ; 7CF3: index $46
    DW MESSAGE_HARRIER_MISSILE_ENDING   ; 7CF5: index $47
    DW MESSAGE_CARRIER_DECK_CHEERING    ; 7CF7: index $48
    DW MESSAGE_BRIEFCASE_REVEALS_SECRET_PLANS ; 7CF9: index $49
    DW MESSAGE_MISSION_SUCCESS          ; 7CFB: index $4A
    DW MESSAGE_CAPTAIN_REPORTS_MISSION_FAILURE ; 7CFD: index $4B
    DW MESSAGE_CANNOT_MOVE_OR_SEE_TYPO_VARIANT ; 7CFF: index $4C
    DW MESSAGE_ANTI_AIRCRAFT_GUN_ENDING ; 7D01: index $4D
    DW MESSAGE_HIT_HEAD_ON_FUSELAGE     ; 7D03: index $4E
    DW MESSAGE_PARACHUTE_SMOTHERING     ; 7D05: index $4F
    DW MESSAGE_HINT_NO_SMOKING          ; 7D07: index $50
    DW MESSAGE_HINT_DONT_BE_A_HERO      ; 7D09: index $51
    DW MESSAGE_HINT_KEEP_TRUCKING       ; 7D0B: index $52
    DW MESSAGE_HINT_WOMAN_WANTS_PRESENT ; 7D0D: index $53
    DW MESSAGE_HINT_ROUGH_SEA           ; 7D0F: index $54
    DW MESSAGE_HINT_BE_CAREFUL          ; 7D11: index $55
    DW MESSAGE_HINT_DONT_SHOOT          ; 7D13: index $56
    DW MESSAGE_HINT_WASTE_HIM           ; 7D15: index $57
    DW MESSAGE_HINT_DRAW_A_MAP          ; 7D17: index $58
    DW MESSAGE_GROUND_APPROACHING_FAST  ; 7D19: index $59
    DW MESSAGE_TOO_DARK_TO_SEE          ; 7D1B: index $5A
    DW MESSAGE_INTERESTING_DARK_CORNER  ; 7D1D: index $5B
    DW MESSAGE_MINE_SHAFT_UNDER_ROCK    ; 7D1F: index $5C
    DW MESSAGE_WARNING_SHEER_SLOPE      ; 7D21: index $5D
    DW MESSAGE_SIGN_LANDING_LIGHT       ; 7D23: index $5E
    DW MESSAGE_NOTHING_SPECIAL          ; 7D25: index $5F
    DW MESSAGE_PLANE_ABOUT_TO_CRASH     ; 7D27: index $60
    DW MESSAGE_ROCK_CELL_NO_WAY_OUT     ; 7D29: index $61

; Message 1 and the start of the primary text region. Selected by the unsafe aircraft exit.
MESSAGE_AIRCRAFT_DOOR_OPENS:
    DB "THE DOOR OPENS,PULLING YOU OUT",$0D ; 7D2B
    DB "WITH A RUSH OF AIR",$0D ; 7D4A
    DB $00 ; 7D5D

; MESSAGE record 2; pointer at $7C6B.
MESSAGE_FATAL_FALL_WITHOUT_PARACHUTE:
    DB "YOU PLUNGE THROUGH THE AIR AND ",$0D ; 7D5E
    DB "LAND,MAKING A LARGE RED MESS.YOU",$0D ; 7D7E
    DB "ARE DEAD!",$0D ; 7D9F
    DB $00 ; 7DA9

; MESSAGE record 3; pointer at $7C6D.
MESSAGE_CANNOT_MOVE_OR_SEE:
    DB "I CAN'T MOVE AND I CAN'T SEE",$0D ; 7DAA
    DB $00 ; 7DC7

; MESSAGE record 4; pointer at $7C6F.
MESSAGE_OBJECT_TOO_BIG:
    DB "I CAN'T IT'S TOO BIG",$0D ; 7DC8
    DB $00 ; 7DDD

; MESSAGE record 5; pointer at $7C71.
MESSAGE_AIRCRAFT_WRECKAGE_EXPLODES:
    DB "THE WHOLE WRECKAGE HAS EXPLODED AND YOU HAVE BEEN BLOWN UP!",$0D ; 7DDE
    DB $00 ; 7E1A

; MESSAGE record 6; pointer at $7C73.
MESSAGE_FEEL_HIDDEN_STRING:
    DB "I CAN FEEL A STRING",$0D ; 7E1B
    DB $00 ; 7E2F

; MESSAGE record 7; pointer at $7C75.
MESSAGE_LUCKY_BEADS_FALL_OUT:
    DB "SOME LUCKY BEADS FALL OUT",$0D ; 7E30
    DB $00 ; 7E4A

; MESSAGE record 8; pointer at $7C77.
MESSAGE_WOMAN_TRADES_BEADS_FOR_KNIFE:
    DB "SHE TAKES THE BEADS AND DROPS",$0D ; 7E4B
    DB "A KNIFE AT YOUR FEET AND RUNS AWAY",$0D ; 7E69
    DB $00 ; 7E8C

; MESSAGE record 9; pointer at $7C79.
MESSAGE_AIRCRAFT_CRASHES_INTO_FOREST:
    DB "THE PLANE HAS CRASHED INTO THE FOREST",$0D ; 7E8D
    DB "AND YOU HAVE DIED IN THE WRECKAGE",$0D ; 7EB3
    DB $00 ; 7ED5

; MESSAGE record 10; pointer at $7C7B.
MESSAGE_PARACHUTE_OPENS:
    DB "THE PARACHUTE OPENS AND YOU",$0D ; 7ED6
    DB "FLOAT DOWN BUT..",$0D ; 7EF2
    DB $00 ; 7F03

; MESSAGE record 11; pointer at $7C7D.
MESSAGE_HUSBANDS_SPEAR_ENDING:
    DB "HER HUSBAND HAS APPEARED AND YOU HAVE A SPEAR THROUGH YOUR HEAD." ; 7F04
    DB "YOU ARE DEAD",$0D ; 7F44
    DB $00 ; 7F51

; MESSAGE record 12; pointer at $7C7F.
MESSAGE_GUARD_PATROLS_TO_SOUTH:
    DB "THE GUARD IS PATROLING TO THE  ",$0D ; 7F52
    DB "SOUTH",$0D ; 7F72
    DB $00 ; 7F78

; MESSAGE record 13; pointer at $7C81.
MESSAGE_GUARD_FOLLOWS_AND_SHOOTS:
    DB "THE GUARD HAS FOLLOWED AND SHOT YOU",$0D ; 7F79
    DB $00 ; 7F9D

; MESSAGE record 14; pointer at $7C83.
MESSAGE_ASK_ATTACK_TARGET:
    DB "AT WHAT?",$0D ; 7F9E
    DB $00 ; 7FA7

; MESSAGE record 15; pointer at $7C85.
MESSAGE_GUARD_DIES_AND_DROPS_EQUIPMENT:
    DB "THE GUARD FALLS TO HIS KNEES,CLUTCHING",$0D ; 7FA8
    DB "HIS CHEST,AND DIES. A GUN AND PENLIGHT",$0D ; 7FCF
    DB "TORCH FALL FROM HIS JACKET",$0D ; 7FF6
    DB $00 ; 8011

; MESSAGE record 16; pointer at $7C87.
MESSAGE_EMPTY:
    DB $00 ; 8012

; MESSAGE record 17; pointer at $7C89.
MESSAGE_GUARDS_HUT_GRAFFITI:
    DB "IT SAYS ",$22,"RICK WAS 'ERE 27/09",$22,$0D ; 8013
    DB $00 ; 8031

; MESSAGE record 18; pointer at $7C8B.
MESSAGE_PLAYER_IN_BOAT:
    DB "YOU ARE IN THE BOAT",$0D ; 8032
    DB $00 ; 8046

; MESSAGE record 19; pointer at $7C8D.
MESSAGE_ASK_TO_PUSH_OFF:
    DB "DO YOU WANT TO PUSH OFF?",$0D ; 8047
    DB $00 ; 8060

; MESSAGE record 20; pointer at $7C8F.
MESSAGE_BOAT_DRIFTS_TO_HALT:
    DB "YOU FLOAT DOWNSTREAM AND",$0D ; 8061
    DB "DRIFT TO A HALT",$0D ; 807A
    DB $00 ; 808A

; MESSAGE record 21; pointer at $7C91.
MESSAGE_ASK_TO_GET_OUT_OF_BOAT:
    DB "DO YOU WANT TO GET OUT",$0D ; 808B
    DB $00 ; 80A2

; MESSAGE record 22; pointer at $7C93.
MESSAGE_EMPTY_BOAT_FLOATS_DOWNSTREAM:
    DB "THE BOAT FLOATS DOWNSTREAM",$0D ; 80A3
    DB $00 ; 80BE

; MESSAGE record 23; pointer at $7C95.
MESSAGE_DOWNSTREAM_HELICOPTER_ENDING:
    DB "YOU FLOAT DOWNSTREAM INTO THE SEA WHERE A PATROLLING HELICOPTER " ; 80BF
    DB "SHOOTS YOU",$0D ; 80FF
    DB $00 ; 810A

; MESSAGE record 24; pointer at $7C97.
MESSAGE_SWAMP_DROWNING:
    DB "YOU HAVE SUNK UP TO YOUR NECK IN",$0D ; 810B
    DB "THE SWAMP AND SLOWLY DROWN",$0D ; 812C
    DB $00 ; 8147

; MESSAGE record 25; pointer at $7C99.
MESSAGE_LEDGE_TOO_HIGH:
    DB "THE LEDGE IS TOO HIGH",$0D ; 8148
    DB $00 ; 815E

; MESSAGE record 26; pointer at $7C9B.
MESSAGE_ERODED_BANK_UNSAFE_CROSSING:
    DB "I'LL KILL MYSELF IF I TRY",$0D ; 815F
    DB $00 ; 8179

; MESSAGE record 27; pointer at $7C9D.
MESSAGE_BRANCH_STUCK_IN_MUD:
    DB "I CAN'T. IT'S STUCK IN THE MUD",$0D ; 817A
    DB $00 ; 8199

; MESSAGE record 28; pointer at $7C9F.
MESSAGE_BRANCH_FORMS_BRIDGE:
    DB "THE STICK FORMS A BRIDGE ACROSS",$0D ; 819A
    DB "THE CREVASSE",$0D ; 81BA
    DB $00 ; 81C7

; MESSAGE record 29; pointer at $7CA1.
MESSAGE_BRIDGE_WOBBLY_BUT_SAFE:
    DB "THE BRANCH IS WOBBLY BUT SAFE",$0D ; 81C8
    DB $00 ; 81E6

; MESSAGE record 30; pointer at $7CA3.
MESSAGE_SAFE_TUMBLE_DOWN_ROCK_FACE:
    DB "I TUMBLE DOWN THE ROCK FACE,BUT",$0D ; 81E7
    DB "LAND SAFELY AT THE BOTTOM",$0D ; 8207
    DB $00 ; 8221

; MESSAGE record 31; pointer at $7CA5.
MESSAGE_ROCK_TOO_STEEP:
    DB "I CANT DO IT.THE ROCK IS TOO STEEP",$0D ; 8222
    DB $00 ; 8245

; MESSAGE record 32; pointer at $7CA7.
MESSAGE_TRUCK_ENGINE_STARTS:
    DB "THE ENGINE TURNS AND BURST INTO LIFE",$0D ; 8246
    DB $00 ; 826B

; MESSAGE record 33; pointer at $7CA9.
MESSAGE_TRUCK_ENGINE_STOPS:
    DB "THE ENGINE WHINES AND STOPS",$0D ; 826C
    DB $00 ; 8288

; MESSAGE record 34; pointer at $7CAB.
MESSAGE_TRUCK_ENGINE_AUDIBLE:
    DB "I CAN HEAR THE ENGINE TURNING",$0D ; 8289
    DB $00 ; 82A7

; MESSAGE record 35; pointer at $7CAD.
MESSAGE_MATCH_LIGHTS_AND_DIES:
    DB "IT LIGHTS AND THEN DIES",$0D ; 82A8
    DB $00 ; 82C0

; MESSAGE record 36; pointer at $7CAF.
MESSAGE_ASK_ROPE_ATTACHMENT_TARGET:
    DB "WHAT TO?",$0D ; 82C1
    DB $00 ; 82CA

; MESSAGE record 37; pointer at $7CB1.
MESSAGE_UNPOWERED_PEDAL_MOVES:
    DB "THE PEDAL SINKS DOWN",$0D ; 82CB
    DB $00 ; 82E0

; MESSAGE record 38; pointer at $7CB3.
MESSAGE_TRUCK_MOVES_WITHOUT_ROPE:
    DB "THE TRUCK MOVES FORWARD,THEN STOPS",$0D ; 82E1
    DB $00 ; 8304

; MESSAGE record 39; pointer at $7CB5.
MESSAGE_TRUCK_PULLS_ROCK_AWAY:
    DB "THE TRUCK MOVES FORWARDS WITH",$0D ; 8305
    DB "A JOLT,PULLING THE ROCK AWAY",$0D ; 8323
    DB $00 ; 8340

; MESSAGE record 40; pointer at $7CB7.
MESSAGE_TUNNEL_TO_SOUTH:
    DB "TO THE SOUTH THERE IS A TUNNEL",$0D ; 8341
    DB $00 ; 8360

; MESSAGE record 41; pointer at $7CB9.
MESSAGE_WALKED_INTO_TUNNEL_ROCK:
    DB "I HAVE JUST WALKED INTO THE ROCK",$0D ; 8361
    DB $00 ; 8382

; MESSAGE record 42; pointer at $7CBB.
MESSAGE_TUNNEL_DARK_AND_DAMP:
    DB "THE PASSAGE IS DARK AND DAMP",$0D ; 8383
    DB $00 ; 83A0

; MESSAGE record 43; pointer at $7CBD.
MESSAGE_SIGN_DANGER_BELOW:
    DB "IT SAYS ",$22,"DANGER BELOW",$22,$0D ; 83A1
    DB $00 ; 83B8

; MESSAGE record 44; pointer at $7CBF.
MESSAGE_CONTROL_SWITCH_CLICKS:
    DB "THE SWITCH CLICKS ACROSS",$0D ; 83B9
    DB $00 ; 83D2

; MESSAGE record 45; pointer at $7CC1.
MESSAGE_LANDING_BULB_BREAKS:
    DB "THE BULB POPS OUT AND SMASHES ON",$0D ; 83D3
    DB "THE ROCKY GROUND",$0D ; 83F4
    DB $00 ; 8405

; MESSAGE record 46; pointer at $7CC3.
MESSAGE_ASK_TARGET_CONTAINER:
    DB "INTO WHAT?",$0D ; 8406
    DB $00 ; 8411

; MESSAGE record 47; pointer at $7CC5.
MESSAGE_LANDING_BULB_IN_WAY:
    DB "I CAN'T, THE BULB IS IN THE WAY",$0D ; 8412
    DB $00 ; 8432

; MESSAGE record 48; pointer at $7CC7.
MESSAGE_LANDING_LIGHT_EXPLOSION_ENDING:
    DB "THERE IS AN ENORMOUS EXPLOSION AS THE",$0D ; 8433
    DB "DYNAMITE EXPLODES. YOU ARE DEAD",$0D ; 8459
    DB $00 ; 8479

; MESSAGE record 49; pointer at $7CC9.
MESSAGE_TANK_DIVERTED_BY_EXPLOSION:
    DB "THERE IS A BIG EXPLOSION AND YOU HEAR",$0D ; 847A
    DB "THE SOUND OF A TANK MOVING",$0D ; 84A0
    DB $00 ; 84BB

; MESSAGE record 50; pointer at $7CCB.
MESSAGE_PATROLLING_TANK_TO_SOUTH:
    DB "TO THE SOUTH I SEE A PATROLLING TANK",$0D ; 84BC
    DB $00 ; 84E1

; MESSAGE record 51; pointer at $7CCD.
MESSAGE_TANK_SHELL_ENDING:
    DB "THE TANK HAS FIRED A SHELL THAT LANDS",$0D ; 84E2
    DB "UNDER YOU AND EXPLODES.",$0D ; 8508
    DB "YOU ARE DEAD",$0D ; 8520
    DB $00 ; 852D

; MESSAGE record 52; pointer at $7CCF.
MESSAGE_PLATFORM_DOOR_SLIDES_OPEN:
    DB "A DOOR TO THE SOUTH SLIDES OPEN",$0D ; 852E
    DB $00 ; 854E

; MESSAGE record 53; pointer at $7CD1.
MESSAGE_ASK_TO_ENTER_SAFE_COMBINATION:
    DB "DO YOU WANT TO ENTER A FOUR FIGURE",$0D ; 854F
    DB "COMBINATION",$0D ; 8572
    DB $00 ; 857E

; MESSAGE record 54; pointer at $7CD3.
MESSAGE_ASK_FOR_FOUR_SAFE_DIGITS:
    DB "PRINT THE FOUR NUMBERS",$0D ; 857F
    DB $00 ; 8596

; MESSAGE record 55; pointer at $7CD5.
MESSAGE_SAFE_DOOR_OPENS:
    DB "THE SAFE DOOR SWINGS OPEN",$0D ; 8597
    DB $00 ; 85B1

; MESSAGE record 56; pointer at $7CD7.
MESSAGE_SAFE_STAYS_CLOSED:
    DB "THE SAFE HAS NOT OPENED",$0D ; 85B2
    DB $00 ; 85CA

; MESSAGE record 57; pointer at $7CD9.
MESSAGE_PLANS_DESCRIBE_INVASION:
    DB "THEY DESCRIBES PLANS FOR A",$0D ; 85CB
    DB "MASSIVE INVASION",$0D ; 85E6
    DB $00 ; 85F7

; MESSAGE record 58; pointer at $7CDB.
MESSAGE_COLONEL_LOOKS_UP_IN_SURPRISE:
    DB "HE LOOKS UP IN SURPRISE",$0D ; 85F8
    DB $00 ; 8610

; MESSAGE record 59; pointer at $7CDD.
MESSAGE_COLONEL_SHOOTS_PLAYER:
    DB "THE COLONEL HAS PULLED A PISTOL FROM",$0D ; 8611
    DB "HIS JACKET AND SHOT YOU",$0D ; 8636
    DB $00 ; 864E

; MESSAGE record 60; pointer at $7CDF.
MESSAGE_TARGET_FALLS_DYING:
    DB "HE FALLS TO THE GROUND DYING",$0D ; 864F
    DB $00 ; 866C

; MESSAGE record 61; pointer at $7CE1.
MESSAGE_GUARD_SHOOTS_PLAYER:
    DB "THE GUARD SPINS AROUND AND SHOOTS YOU",$0D ; 866D
    DB $00 ; 8693

; MESSAGE record 62; pointer at $7CE3.
MESSAGE_NPC_SALUTES_PLAYER:
    DB "HE STANDS UP AND SALUTES YOU",$0D ; 8694
    DB $00 ; 86B1

; MESSAGE record 63; pointer at $7CE5.
MESSAGE_FLIGHT_OPERATOR_LOOKS_UP_IN_HORROR:
    DB "THE FLIGHT OPERATOR LOOKS UP IN HORROR",$0D ; 86B2
    DB $00 ; 86D9

; MESSAGE record 64; pointer at $7CE7.
MESSAGE_FLIGHT_OPERATOR_ESCAPES:
    DB "THE OPERATOR RUSHES FOR THE DOOR",$0D ; 86DA
    DB "AND ESCAPES",$0D ; 86FB
    DB $00 ; 8707

; MESSAGE record 65; pointer at $7CE9.
MESSAGE_HELICOPTER_CRASHES_INTO_CEILING:
    DB "THE ENGINE BURST INTO LIFE,AND THE",$0D ; 8708
    DB "HELICOPTER RISES WHERE IT CRASHES",$0D ; 872B
    DB "INTO THE CEILING AND EXPLODES.YOU",$0D ; 874D
    DB "ARE DEAD",$0D ; 876F
    DB $00 ; 8778

; MESSAGE record 66; pointer at $7CEB.
MESSAGE_HELICOPTER_TAKES_OFF_AS_CEILING_OPENS:
    DB "THE ENGINE BURST INTO LIFE, AND AS",$0D ; 8779
    DB "IT RISES YOU SEE THE CEILING ABOVE",$0D ; 879C
    DB "YOU SLIDING OPEN",$0D ; 87BF
    DB $00 ; 87D0

; MESSAGE record 67; pointer at $7CED.
MESSAGE_CARRIER_SIGHTED_TO_SOUTH:
    DB "IN THE DISTANCE TO THE SOUTH, THROUGH",$0D ; 87D1
    DB "THE CLOUD, YOU SEE AN AIRCRAFT CARRIER",$0D ; 87F7
    DB $00 ; 881E

; MESSAGE record 68; pointer at $7CEF.
MESSAGE_HELICOPTER_LOST_IN_CLOUD:
    DB "YOU ARE LOST IN THICK CLOUD. YOUR",$0D ; 881F
    DB "BLADES SLOW DOWN AS THE FUEL GAUGE",$0D ; 8841
    DB "DROPSAND YOU PLUNGE TO THE GROUND DYING IN THE EXPLOSION",$0D ; 8864
    DB $00 ; 889D

; MESSAGE record 69; pointer at $7CF1.
MESSAGE_HARRIERS_LAUNCHED_FROM_CARRIER:
    DB "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER",$0D ; 889E
    DB $00 ; 88D4

; MESSAGE record 70; pointer at $7CF3.
MESSAGE_HARRIER_PILOT_WAVES:
    DB "ONE OF THE PILOTS WAVES AND THEY RETURN TO THE CARRIER",$0D ; 88D5
    DB $00 ; 890C

; MESSAGE record 71; pointer at $7CF5.
MESSAGE_HARRIER_MISSILE_ENDING:
    DB "TO YOUR HORROR A BEAM OF FIRE",$0D ; 890D
    DB "APPROACHES YOUR HELICOPTER. WITH",$0D ; 892B
    DB "AN ENORMOUSE EXPLOSION THE MISSILE",$0D ; 894C
    DB "DESTROYS YOU. YOU ARE DEAD",$0D ; 896F
    DB $00 ; 898A

; MESSAGE record 72; pointer at $7CF7.
MESSAGE_CARRIER_DECK_CHEERING:
    DB "THE DECK IS COVERED WITH CHEERING",$0D ; 898B
    DB "SAILORS",$0D ; 89AD
    DB $00 ; 89B5

; MESSAGE record 73; pointer at $7CF9.
MESSAGE_BRIEFCASE_REVEALS_SECRET_PLANS:
    DB "THE BRIEFCASE IS OPENED TO REVEAL",$0D ; 89B6
    DB "SECRET PLANS",$0D ; 89D8
    DB $00 ; 89E5

; MESSAGE record 74; pointer at $7CFB.
MESSAGE_MISSION_SUCCESS:
    DB "THE SECRET PLANS ARE OF GREAT MILITARY",$0D ; 89E6
    DB "IMPORTANCE. WELL DONE ON YOUR SUCCESS",$0D ; 8A0D
    DB "AND SKILL.",$00 ; 8A33

; 42 zero bytes after the terminator of message 74 and before message 75. The aligned residual copy has the same gap at $9B6C.
PRIMARY_MESSAGE_ZERO_FILL:
    DS 42,$00 ; 8A3E: captured zero fill

; MESSAGE record 75; pointer at $7CFD.
MESSAGE_CAPTAIN_REPORTS_MISSION_FAILURE:
    DB "THE CAPTAIN WALKS UP AND INFORMS YOU",$0D ; 8A68
    DB "THAT YOU HAVE FAILED IN YOUR TASK,YOU",$0D ; 8A8D
    DB "HAVE NOT SUCCEEDED IN YOUR ADVENTURE",$0D ; 8AB3
    DB "BUT ONLY YOU CAN FIND OUT WHY",$0D ; 8AD8
    DB $00 ; 8AF6

; MESSAGE record 76; pointer at $7CFF.
MESSAGE_CANNOT_MOVE_OR_SEE_TYPO_VARIANT:
    DB "I ACN'T MOVE AND I CAN'T SEE",$0D ; 8AF7
    DB $00 ; 8B14

; MESSAGE record 77; pointer at $7D01.
MESSAGE_ANTI_AIRCRAFT_GUN_ENDING:
    DB "THE ANTI AIRCRAFT GUN STARTS FIRING.",$0D ; 8B15
    DB "SUDDENLY YOUR WING BREAKS AND YOU",$0D ; 8B3A
    DB "PLUNGE TO THE GROUND, DEAD",$0D ; 8B5C
    DB $00 ; 8B77

; MESSAGE record 78; pointer at $7D03.
MESSAGE_HIT_HEAD_ON_FUSELAGE:
    DB "I'VE HIT MY HEAD ON THE FUSELAGE",$0D ; 8B78
    DB $00 ; 8B99

; MESSAGE record 79; pointer at $7D05.
MESSAGE_PARACHUTE_SMOTHERING:
    DB "THE PARACHUTE IS SMOTHERING ME",$0D ; 8B9A
    DB $00 ; 8BB9

; MESSAGE record 80; pointer at $7D07.
MESSAGE_HINT_NO_SMOKING:
    DB "NO SMOKING",$0D ; 8BBA
    DB $00 ; 8BC5

; MESSAGE record 81; pointer at $7D09.
MESSAGE_HINT_DONT_BE_A_HERO:
    DB "DON'T BE A HERO",$0D ; 8BC6
    DB $00 ; 8BD6

; MESSAGE record 82; pointer at $7D0B.
MESSAGE_HINT_KEEP_TRUCKING:
    DB "KEEP ON TRUCKING",$0D ; 8BD7
    DB $00 ; 8BE8

; MESSAGE record 83; pointer at $7D0D.
MESSAGE_HINT_WOMAN_WANTS_PRESENT:
    DB "SHE WANTS A PRESENT",$0D ; 8BE9
    DB $00 ; 8BFD

; Four bytes after the live message's terminator match the aligned residual wording's tail. Consistent with an in-place replacement by a shorter message.
MESSAGE_83_OLD_WORDING_TAIL:
    DB "NE",$0D,$00 ; 8BFE: suffix of earlier message wording

; MESSAGE record 84; pointer at $7D0F.
MESSAGE_HINT_ROUGH_SEA:
    DB "THE SEA LOOKS ROUGH",$0D ; 8C02
    DB $00 ; 8C16

; MESSAGE record 85; pointer at $7D11.
MESSAGE_HINT_BE_CAREFUL:
    DB "BE CAREFULL",$0D ; 8C17
    DB $00 ; 8C23

; MESSAGE record 86; pointer at $7D13.
MESSAGE_HINT_DONT_SHOOT:
    DB "DON'T SHOOT",$0D ; 8C24
    DB $00 ; 8C30

; MESSAGE record 87; pointer at $7D15.
MESSAGE_HINT_WASTE_HIM:
    DB "WASTE HIM",$0D ; 8C31
    DB $00 ; 8C3B

; MESSAGE record 88; pointer at $7D17.
MESSAGE_HINT_DRAW_A_MAP:
    DB "TRY DRAWING A MAP",$0D ; 8C3C
    DB $00 ; 8C4E

; MESSAGE record 89; pointer at $7D19.
MESSAGE_GROUND_APPROACHING_FAST:
    DB "I SEE THE GROUND APPROACHING VERY FAST",$0D ; 8C4F
    DB $00 ; 8C76

; MESSAGE record 90; pointer at $7D1B.
MESSAGE_TOO_DARK_TO_SEE:
    DB "IT'S TOO DARK. I CAN'T SEE ANYTHING",$0D ; 8C77
    DB $00 ; 8C9B

; MESSAGE record 91; pointer at $7D1D.
MESSAGE_INTERESTING_DARK_CORNER:
    DB "THERE IS A DARK CORNER WHICH LOOKS",$0D ; 8C9C
    DB "INTERESTING",$0D ; 8CBF
    DB $00 ; 8CCB

; MESSAGE record 92; pointer at $7D1F.
MESSAGE_MINE_SHAFT_UNDER_ROCK:
    DB "THERE SEEMS TO BE A MINE SHAFT UNDER",$0D ; 8CCC
    DB "THE ROCK",$0D ; 8CF1
    DB $00 ; 8CFA

; MESSAGE record 93; pointer at $7D21.
MESSAGE_WARNING_SHEER_SLOPE:
    DB "THERE IS A VERY SHEER SLOPE GOING DOWN. BE WARNED",$0D ; 8CFB
    DB $00 ; 8D2D

; MESSAGE record 94; pointer at $7D23.
MESSAGE_SIGN_LANDING_LIGHT:
    DB "THERE IS A SIGN ABOVE THE SWITCH SAYING ",$22,"LANDING LIGHT",$22,$0D ; 8D2E
    DB $00 ; 8D66

; MESSAGE record 95; pointer at $7D25.
MESSAGE_NOTHING_SPECIAL:
    DB "I SEE NOTHING SPECIAL",$0D ; 8D67
    DB $00 ; 8D7D

; MESSAGE record 96; pointer at $7D27.
MESSAGE_PLANE_ABOUT_TO_CRASH:
    DB "THE PLANE IS ABOUT TO CRASH",$0D ; 8D7E
    DB $00 ; 8D9A

; MESSAGE record 97; pointer at $7D29.
MESSAGE_ROCK_CELL_NO_WAY_OUT:
    DB "I AM AFRAID THERE IS NO WAY OUT OF HERE",$0D ; 8D9B
    DB $00 ; 8DC3

; Verb/noun six-byte rules; condition and action pointers interpreted by rule scanner. Walkthrough GET PARACHUTE, observed steps 1, 18. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 1 of 130: Command verb GET/PICK/TAKE ($0D); noun PARA ($23).
; Requires ALL: current room is 0 (AIRCRAFT).
; On pass: ACTIONS_GET_PARACHUTE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
COMMAND_RULES:
    DB TOKEN_GET,TOKEN_PARACHUTE ; 8DC4: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT,ACTIONS_GET_PARACHUTE

; Room 0, WEAR/STRAP parachute; ACT_WEAR object 1 then latch variable 18. GET then WEAR tested via MCP keyboard. Walkthrough WEAR PARACHUTE, observed steps 2, 19. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 2 of 130: Command verb WEAR/STRA ($11); noun PARA ($23).
; Requires ALL: current room is 0 (AIRCRAFT).
; On pass: ACTIONS_WEAR_PARACHUTE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_WEAR_PARACHUTE:
    DB TOKEN_WEAR,TOKEN_PARACHUTE ; 8DCA: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT,ACTIONS_WEAR_PARACHUTE

; Room 0, PULL/OPEN lever, variable 18 clear -> messages 1 and 2, then death. MCP keyboard run confirmed the fatal fall and retry prompt.
; Command rule 3 of 130: Command verb PULL/OPEN ($10); noun DOOR/LEVE ($24).
; Requires ALL: current room is 0 (AIRCRAFT); variable 18 (PARACHUTE_EXIT_SAFE) is zero.
; On pass: ACTIONS_UNSAFE_AIRCRAFT_EXIT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_UNSAFE_AIRCRAFT_EXIT:
    DB TOKEN_PULL_OR_OPEN,TOKEN_DOOR_OR_LEVER ; 8DD0: verb, noun ($FF=wildcard)
    DW COND_UNSAFE_AIRCRAFT_EXIT,ACTIONS_UNSAFE_AIRCRAFT_EXIT

; Room 0, PULL/OPEN lever, variable 18 set -> room 58, clear counter 4, redescribe. MCP verified. Walkthrough PULL LEVER, observed steps 3, 20. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 4 of 130: Command verb PULL/OPEN ($10); noun DOOR/LEVE ($24).
; Requires ALL: current room is 0 (AIRCRAFT); variable 18 (PARACHUTE_EXIT_SAFE) is nonzero.
; On pass: ACTIONS_SAFE_AIRCRAFT_EXIT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SAFE_AIRCRAFT_EXIT:
    DB TOKEN_PULL_OR_OPEN,TOKEN_DOOR_OR_LEVER ; 8DD6: verb, noun ($FF=wildcard)
    DW COND_SAFE_AIRCRAFT_EXIT,ACTIONS_SAFE_AIRCRAFT_EXIT

; Room 58, PULL/OPEN cord -> consume packed chute, create opened chute, move to room 59. MCP verified. Walkthrough PULL CORD, observed steps 4, 21. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 5 of 130: Command verb PULL/OPEN ($10); noun CORD ($25).
; Requires ALL: current room is 58 (MID AIR).
; On pass: ACTIONS_PULL_PARACHUTE_CORD. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_PULL_PARACHUTE_CORD:
    DB TOKEN_PULL_OR_OPEN,TOKEN_CORD ; 8DDC: verb, noun ($FF=wildcard)
    DW COND_IN_MID_AIR,ACTIONS_PULL_PARACHUTE_CORD

; Room 59, REMOVE parachute -> room 2 (jungle clearing). This is not the generic worn-item removal handler. MCP verified. Walkthrough REMOVE PARACHUTE, observed steps 5, 22. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 6 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun PARA ($23).
; Requires ALL: current room is 59 (PARACHUTE BUNDLE).
; On pass: ACTIONS_ESCAPE_PARACHUTE_BUNDLE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ESCAPE_PARACHUTE_BUNDLE:
    DB TOKEN_DROP,TOKEN_PARACHUTE ; 8DE2: verb, noun ($FF=wildcard)
    DW COND_IN_PARACHUTE_BUNDLE,ACTIONS_ESCAPE_PARACHUTE_BUNDLE

; Game rule decoded from the ordered rule table.
; Command rule 7 of 130: Command verb INVE/I ($4C); noun ANY ($FF).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_PRINT_INVENTORY_FINISH_LIST_AND_RESTART_AUTOMATIC_92A2. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INVE_I_ANY_ALWAYS_AT_90E5_8DE8:
    DB TOKEN_INVENTORY,RULE_ANY_TOKEN ; 8DE8: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E5,ACTIONS_PRINT_INVENTORY_FINISH_LIST_AND_RESTART_AUTOMATIC_92A2

; Game rule decoded from the ordered rule table.
; Command rule 8 of 130: Command verb GET/PICK/TAKE ($0D); noun PARA ($23).
; Requires ALL: object 35 (LARGE ROCK WITH AN INSET GRIP) is in the room, held or worn.
; On pass: ACTIONS_SAY_I_CAN_T_IT_S_TOO_BIG_92A3. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_PICK_TAKE_PARA_LARGE_ROCK_WITH_AN_INSET_GRIP_8DEE:
    DB TOKEN_GET,TOKEN_PARACHUTE ; 8DEE: verb, noun ($FF=wildcard)
    DW COND_LARGE_ROCK_WITH_AN_INSET_GRIP_ACCESSIBLE,ACTIONS_SAY_I_CAN_T_IT_S_TOO_BIG_92A3

; Game rule decoded from the ordered rule table.
; Command rule 9 of 130: Command verb GET/PICK/TAKE ($0D); noun MATC/SPAR ($13).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_GET_MATCH_92A6. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_PICK_TAKE_MATC_SPAR_ALWAYS_AT_90E9_8DF4:
    DB TOKEN_GET,TOKEN_MATCH ; 8DF4: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_GET_MATCH_92A6

; Unconditional GET BRANCH row. It targets loose object 4 and leaves the scan whether GET succeeds or fails. Walkthrough GET BRANCH, observed steps 8, 25. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 10 of 130: Command verb GET/PICK/TAKE ($0D); noun BRAN/STIC ($2E).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_GET_LOOSE_BRANCH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_LOOSE_BRANCH:
    DB TOKEN_GET,TOKEN_BRANCH ; 8DFA: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_GET_LOOSE_BRANCH

; Walkthrough GET ROPE, observed steps 50. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 11 of 130: Command verb GET/PICK/TAKE ($0D); noun ROPE ($33).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_92AC_GET_ROPE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E00_GET_ROPE:
    DB TOKEN_GET,TOKEN_ROPE ; 8E00: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_92AC_GET_ROPE

; Walkthrough GET EXPLOSIVE, observed steps 73. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 12 of 130: Command verb GET/PICK/TAKE ($0D); noun PLAS/EXPL/DYNA ($35).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_92AF_GET_EXPLOSIVE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E06_GET_EXPLOSIVE:
    DB TOKEN_GET,TOKEN_EXPLOSIVE ; 8E06: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_92AF_GET_EXPLOSIVE

; Try to pick up the beads with the generic GET handler. Walkthrough GET BEADS, observed steps 11, 28. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 13 of 130: Command verb GET/PICK/TAKE ($0D); noun LUCK/BEAD ($28).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_GET_LUCKY_BEADS. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_LUCKY_BEADS:
    DB TOKEN_GET,TOKEN_BEADS ; 8E0C: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_GET_LUCKY_BEADS

; Walkthrough GET TORCH, observed steps 42. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 14 of 130: Command verb GET/PICK/TAKE ($0D); noun PEN/TORC ($3C).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_92B5_GET_TORCH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E12_GET_TORCH:
    DB TOKEN_GET,TOKEN_TORCH ; 8E12: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_92B5_GET_TORCH

; Walkthrough GET GUN, observed steps 41. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 15 of 130: Command verb GET/PICK/TAKE ($0D); noun GUN ($3D).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_92B8_GET_GUN. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E18_GET_GUN:
    DB TOKEN_GET,TOKEN_GUN ; 8E18: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_92B8_GET_GUN

; Walkthrough GET KNIFE, observed steps 17, 34. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 16 of 130: Command verb GET/PICK/TAKE ($0D); noun KNIF ($2A).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_92BB_GET_KNIFE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E1E_GET_KNIFE:
    DB TOKEN_GET,TOKEN_KNIFE ; 8E1E: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_92BB_GET_KNIFE

; GET BRIEFCASE always selects object 23, the closed case. No decoded rule picks up the open case (object 46). Walkthrough GET BRIEFCASE, observed steps 96. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 17 of 130: Command verb GET/PICK/TAKE ($0D); noun BRIE ($3F).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_GET_CLOSED_BRIEFCASE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_CLOSED_BRIEFCASE:
    DB TOKEN_GET,TOKEN_BRIEFCASE ; 8E24: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_GET_CLOSED_BRIEFCASE

; GET PLANS or GET SECRET selects the loose plans object 24.
; Command rule 18 of 130: Command verb GET/PICK/TAKE ($0D); noun SECR/PLAN ($40).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_GET_LOOSE_SECRET_PLANS. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_GET_LOOSE_SECRET_PLANS:
    DB TOKEN_GET,TOKEN_SECRET_PLANS ; 8E2A: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_GET_LOOSE_SECRET_PLANS

; The WEAR command drops the beads before attempting to wear them. The wear action then rejects their room location.
; Command rule 19 of 130: Command verb WEAR/STRA ($11); noun LUCK/BEAD ($28).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_THEN_TRY_TO_WEAR_BEADS. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_WEAR_BEADS_DROPS_THEM:
    DB TOKEN_WEAR,TOKEN_BEADS ; 8E30: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_90E9,ACTIONS_DROP_THEN_TRY_TO_WEAR_BEADS

; Game rule decoded from the ordered rule table.
; Command rule 20 of 130: Command verb ATTA/LAND/LIGH/BULB ($39); noun MATC/SPAR ($13).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE); object 3 (MATCH) is in the room, held or
; worn.
; On pass: ACTIONS_SAY_THE_WHOLE_WRECKAGE_HAS_EXPLODED_AND_YOU_HAVE_92C9. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ATTA_LAND_LIGH_BULB_MATC_SPAR_IN_AIRCRAFT_WRECKAGE_8E36:
    DB TOKEN_LANDING_LIGHT_OR_BULB,TOKEN_MATCH ; 8E36: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE_MATCH_ACCESSIBLE,ACTIONS_SAY_THE_WHOLE_WRECKAGE_HAS_EXPLODED_AND_YOU_HAVE_92C9

; The wreckage corner reveals the string when the beads are away. Walkthrough FEEL CORNER, observed steps 9, 26. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 21 of 130: Command verb FEEL/GROP/TOUC ($12); noun CORN ($26).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE); object 16 (LUCKY BEADS) is absent from
; room and inventory.
; On pass: ACTIONS_REPORT_HIDDEN_STRING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_FEEL_FOR_BEADS_STRING_IN_WRECKAGE:
    DB TOKEN_FEEL,TOKEN_CORNER ; 8E3C: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE_AND_LUCKY_BEADS_ABSENT,ACTIONS_REPORT_HIDDEN_STRING

; PULL STRING creates the beads when they are away from the wreckage and inventory. FEEL CORNER stores no prerequisite. Walkthrough PULL STRING, observed steps 10, 27. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 22 of 130: Command verb PULL/OPEN ($10); noun STRI ($27).
; Requires ALL: object 16 (LUCKY BEADS) is absent from room and inventory; current room is 24
; (AIRCRAFT WRECKAGE).
; On pass: ACTIONS_REVEAL_BEADS_FROM_STRING. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_PULL_STRING_TO_REVEAL_BEADS:
    DB TOKEN_PULL_OR_OPEN,TOKEN_STRING ; 8E42: verb, noun ($FF=wildcard)
    DW COND_LUCKY_BEADS_ABSENT_AND_IN_AIRCRAFT_WRECKAGE,ACTIONS_REVEAL_BEADS_FROM_STRING

; Require the beads held or worn, the grass-plain room and the woman accessible. Walkthrough GIVE BEADS, observed steps 16, 33. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 23 of 130: Command verb GIVE/DONA ($14); noun LUCK/BEAD ($28).
; Requires ALL: object 16 (LUCKY BEADS) is held or worn; current room is 4 (GRASS PLAIN); object 8
; (NATIVE WOMAN) is in the room, held or worn.
; On pass: ACTIONS_EXCHANGE_BEADS_FOR_KNIFE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TRADE_BEADS_FOR_KNIFE:
    DB TOKEN_GIVE,TOKEN_BEADS ; 8E48: verb, noun ($FF=wildcard)
    DW COND_BEADS_CARRIED_IN_GRASS_PLAIN_WOMAN_ACCESSIBLE,ACTIONS_EXCHANGE_BEADS_FOR_KNIFE

; Game rule decoded from the ordered rule table.
; Command rule 24 of 130: Command verb RAPE/SCRE/FUCK ($15); noun NAT/WOMA ($34).
; Requires ALL: current room is 4 (GRASS PLAIN); object 8 (NATIVE WOMAN) is in the room, held or
; worn.
; On pass: ACTIONS_SAY_HER_HUSBAND_HAS_APPEARED_AND_YOU_HAVE_A_SPEAR_92DF. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_RAPE_SCRE_FUCK_NAT_WOMA_IN_GRASS_PLAIN_WOMAN_8E4E:
    DB TOKEN_ASSAULT_WOMAN,TOKEN_WOMAN ; 8E4E: verb, noun ($FF=wildcard)
    DW COND_IN_GRASS_PLAIN_WOMAN_ACCESSIBLE,ACTIONS_SAY_HER_HUSBAND_HAS_APPEARED_AND_YOU_HAVE_A_SPEAR_92DF

; Game rule decoded from the ordered rule table.
; Command rule 25 of 130: Command verb THRO/HURL ($16); noun KNIF ($2A).
; Requires ALL: current room is 25 (GUARDED CLEARING).
; On pass: ACTIONS_SAY_AT_WHAT_92E2. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_THRO_HURL_KNIF_IN_GUARDED_CLEARING_8E54:
    DB TOKEN_THROW,TOKEN_KNIFE ; 8E54: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_CLEARING,ACTIONS_SAY_AT_WHAT_92E2

; Walkthrough KILL GUARD, observed steps 40. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 26 of 130: Command verb SHOO/KILL/AT ($20); noun PARO/GUAR ($29).
; Requires ALL: current room is 25 (GUARDED CLEARING); object 5 (GUARD) is in the room, held or
; worn.
; On pass: ACTIONS_92E5_KILL_GUARD. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E5A_KILL_GUARD:
    DB TOKEN_SHOOT_OR_KILL,TOKEN_GUARD ; 8E5A: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_CLEARING_AND_GUARD_HERE_OR_OWNED_AT_9103,ACTIONS_92E5_KILL_GUARD

; Walkthrough READ GRAFFITI, observed steps 44. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 27 of 130: Command verb READ/LOOK ($18); noun GRAF ($47).
; Requires ALL: current room is 26 (GUARDS HUT).
; On pass: ACTIONS_92F0_READ_GRAFFITI. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8E60_READ_GRAFFITI:
    DB TOKEN_READ_OR_LOOK,TOKEN_GRAFFITI ; 8E60: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDS_HUT_AT_9108,ACTIONS_92F0_READ_GRAFFITI

; Entering the boat from room 55 starts the journey. Walkthrough ENTER BOAT, observed steps 46. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 28 of 130: Command verb ENTE/BOAR ($48); noun BOAT ($32).
; Requires ALL: current room is 55 (RIVER COVE).
; On pass: ACTIONS_START_BOAT_JOURNEY. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ENTER_BOAT_AT_COVE:
    DB TOKEN_ENTER_OR_BOARD,TOKEN_BOAT ; 8E66: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_COVE,ACTIONS_START_BOAT_JOURNEY

; YES at the cove with the journey flag set moves downstream to room 29. Walkthrough YES, observed steps 47. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 29 of 130: Command verb YES/Y ($49); noun ANY ($FF).
; Requires ALL: current room is 55 (RIVER COVE); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
; On pass: ACTIONS_FLOAT_TO_RIVER_BANK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CONFIRM_BOAT_DEPARTURE:
    DB TOKEN_YES,RULE_ANY_TOKEN ; 8E6C: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_COVE_AND_BOAT_JOURNEY_ACTIVE_SET_AT_910E,ACTIONS_FLOAT_TO_RIVER_BANK

; YES in room 29 removes the boat and clears the journey flag. Room 29 is the only condition in this row. Walkthrough YES, observed steps 48. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 30 of 130: Command verb YES/Y ($49); noun ANY ($FF).
; Requires ALL: current room is 29 (RIVER BANK).
; On pass: ACTIONS_LEAVE_BOAT_AND_CLEAR_JOURNEY. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_LEAVE_BOAT_AT_RIVER_BANK:
    DB TOKEN_YES,RULE_ANY_TOKEN ; 8E72: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_BANK,ACTIONS_LEAVE_BOAT_AND_CLEAR_JOURNEY

; NO on the river bank with a journey active selects the fatal drift ending.
; Command rule 31 of 130: Command verb NO ($4F); noun ANY ($FF).
; Requires ALL: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
; On pass: ACTIONS_BOAT_DRIFT_ENDING_AFTER_NO. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DECLINE_LEAVING_BOAT_AT_BANK:
    DB TOKEN_NO,RULE_ANY_TOKEN ; 8E78: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET_AT_9116,ACTIONS_BOAT_DRIFT_ENDING_AFTER_NO

; Game rule decoded from the ordered rule table.
; Command rule 32 of 130: Command verb UP/U ($01); noun ANY ($FF).
; Requires ALL: current room is 18 (ROCKY GROUND).
; On pass: ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_9307. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_UP_U_ANY_IN_ROCKY_GROUND_8E7E:
    DB DIR_UP,RULE_ANY_TOKEN ; 8E7E: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_GROUND,ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_9307

; Game rule decoded from the ordered rule table.
; Command rule 33 of 130: Command verb UP/U ($01); noun ANY ($FF).
; Requires ALL: current room is 18 (ROCKY GROUND).
; On pass: ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_930A. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_UP_U_ANY_IN_ROCKY_GROUND_AT_911E_8E84:
    DB DIR_UP,RULE_ANY_TOKEN ; 8E84: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_GROUND_AT_911E,ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_930A

; Without the bridge flag the command response rejects the crossing.
; Command rule 34 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero.
; On pass: ACTIONS_REFUSE_ERODED_BANK_CROSSING. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SOUTH_BLOCKED_AT_ERODED_BANK:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8E8A: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR,ACTIONS_REFUSE_ERODED_BANK_CROSSING

; Game rule decoded from the ordered rule table.
; Command rule 35 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero.
; On pass: ACTIONS_REFUSE_ERODED_BANK_CROSSING. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8E8A.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_SOUT_S_ANY_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR_8E90:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8E90: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR,ACTIONS_REFUSE_ERODED_BANK_CROSSING

; DROP BRANCH on the eroded bank builds the bridge when the loose branch is carried. Walkthrough DROP BRANCH, observed steps 56. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 36 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun BRAN/STIC ($2E).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero; object
; 4 (BRANCH) is held or worn.
; On pass: ACTIONS_BUILD_BRANCH_BRIDGE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_BRANCH_TO_BUILD_BRIDGE:
    DB TOKEN_DROP,TOKEN_BRANCH ; 8E96: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR_BRANCH_CARRIED,ACTIONS_BUILD_BRANCH_BRIDGE

; LAY BRANCH and BRIDGE BRANCH use the same build list as DROP BRANCH.
; Command rule 37 of 130: Command verb BRID/LAY ($19); noun BRAN/STIC ($2E).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero; object
; 4 (BRANCH) is held or worn.
; On pass: ACTIONS_BUILD_BRANCH_BRIDGE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_LAY_BRANCH_TO_BUILD_BRIDGE:
    DB TOKEN_BRIDGE_OR_LAY,TOKEN_BRANCH ; 8E9C: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR_BRANCH_CARRIED,ACTIONS_BUILD_BRANCH_BRIDGE

; The bridge flag permits SOUTH from room 5 to room 6. Walkthrough SOUTH, observed steps 57. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 38 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is nonzero.
; On pass: ACTIONS_CROSS_BRANCH_BRIDGE_SOUTH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CROSS_BRANCH_BRIDGE_SOUTH:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8EA2: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_AND_BRANCH_BRIDGE_BUILT_SET,ACTIONS_CROSS_BRANCH_BRIDGE_SOUTH

; Game rule decoded from the ordered rule table.
; Command rule 39 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is nonzero.
; On pass: ACTIONS_CROSS_BRANCH_BRIDGE_SOUTH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8EA2.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_SOUT_S_ANY_IN_ERODED_BANK_AND_BRANCH_BRIDGE_BUILT_8EA8:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8EA8: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_AND_BRANCH_BRIDGE_BUILT_SET,ACTIONS_CROSS_BRANCH_BRIDGE_SOUTH

; Would print the stuck-in-mud response. The earlier unconditional GET BRANCH rule exits the scan even when the loose object is absent.
; Command rule 40 of 130: Command verb GET/PICK/TAKE ($0D); noun BRAN/STIC ($2E).
; Requires ALL: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is nonzero.
; On pass: ACTIONS_REPORT_BRIDGE_STUCK_IN_MUD. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; The earlier rule at $8DFA matches these tokens without conditions and leaves the scan.
RULE_RETRIEVE_BRIDGE_BRANCH_SHADOWED:
    DB TOKEN_GET,TOKEN_BRANCH ; 8EAE: verb, noun ($FF=wildcard)
    DW COND_IN_ERODED_BANK_AND_BRANCH_BRIDGE_BUILT_SET,ACTIONS_REPORT_BRIDGE_STUCK_IN_MUD

; Walkthrough DOWN, observed steps 51. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 41 of 130: Command verb DOWN/D ($02); noun ANY ($FF).
; Requires ALL: current room is 30 (MOUNTAIN SHELTER).
; On pass: ACTIONS_9323_DOWN. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8EB4_DOWN:
    DB DIR_DOWN,RULE_ANY_TOKEN ; 8EB4: verb, noun ($FF=wildcard)
    DW COND_IN_MOUNTAIN_SHELTER,ACTIONS_9323_DOWN

; Game rule decoded from the ordered rule table.
; Command rule 42 of 130: Command verb DOWN/D ($02); noun ANY ($FF).
; Requires ALL: current room is 30 (MOUNTAIN SHELTER).
; On pass: ACTIONS_9323_DOWN. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8EB4.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_DOWN_D_ANY_IN_MOUNTAIN_SHELTER_8EBA:
    DB DIR_DOWN,RULE_ANY_TOKEN ; 8EBA: verb, noun ($FF=wildcard)
    DW COND_IN_MOUNTAIN_SHELTER,ACTIONS_9323_DOWN

; Game rule decoded from the ordered rule table.
; Command rule 43 of 130: Command verb UP/U ($01); noun ANY ($FF).
; Requires ALL: current room is 18 (ROCKY GROUND).
; On pass: ACTIONS_SAY_I_CANT_DO_IT_THE_ROCK_IS_TOO_STEEP_9328. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_UP_U_ANY_IN_ROCKY_GROUND_AT_9135_8EC0:
    DB DIR_UP,RULE_ANY_TOKEN ; 8EC0: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_GROUND_AT_9135,ACTIONS_SAY_I_CANT_DO_IT_THE_ROCK_IS_TOO_STEEP_9328

; Game rule decoded from the ordered rule table.
; Command rule 44 of 130: Command verb UP/U ($01); noun ANY ($FF).
; Requires ALL: current room is 18 (ROCKY GROUND).
; On pass: ACTIONS_SAY_I_CANT_DO_IT_THE_ROCK_IS_TOO_STEEP_9328. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8EC0.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_UP_U_ANY_IN_ROCKY_GROUND_AT_9135_8EC6:
    DB DIR_UP,RULE_ANY_TOKEN ; 8EC6: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_GROUND_AT_9135,ACTIONS_SAY_I_CANT_DO_IT_THE_ROCK_IS_TOO_STEEP_9328

; PUSH BUTTON starts the engine when it is off. Walkthrough PUSH BUTTON, observed steps 69. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 45 of 130: Command verb PUSH/PRES/TURN ($0F); noun BUTT/STAR ($30).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; zero.
; On pass: ACTIONS_START_TRUCK_ENGINE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_START_TRUCK_ENGINE:
    DB TOKEN_PUSH,TOKEN_STARTER_BUTTON ; 8ECC: verb, noun ($FF=wildcard)
    DW COND_IN_AUTOMATIC_TIPPER_TRUCK_AND_TRUCK_ENGINE_RUNNING_CLEAR,ACTIONS_START_TRUCK_ENGINE

; PUSH BUTTON stops the engine when it is already running.
; Command rule 46 of 130: Command verb PUSH/PRES/TURN ($0F); noun BUTT/STAR ($30).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; nonzero.
; On pass: ACTIONS_STOP_TRUCK_ENGINE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_STOP_TRUCK_ENGINE:
    DB TOKEN_PUSH,TOKEN_STARTER_BUTTON ; 8ED2: verb, noun ($FF=wildcard)
    DW COND_IN_TRUCK_ENGINE_RUNNING_SET_AT_913D,ACTIONS_STOP_TRUCK_ENGINE

; TIE ROPE in room 15 asks for a target. The command stores no pending target state. Walkthrough TIE ROPE, observed steps 64, 66. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 47 of 130: Command verb TIE/FIX ($1A); noun ROPE ($33).
; Requires ALL: current room is 15 (MINING GROUND).
; On pass: ACTIONS_ASK_ROPE_ATTACHMENT_TARGET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ASK_WHERE_TO_TIE_ROPE:
    DB TOKEN_TIE,TOKEN_ROPE ; 8ED8: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND,ACTIONS_ASK_ROPE_ATTACHMENT_TARGET

; Accessible loose rope selects the rock-first action list. The action's DROP still requires a held or worn rope. Walkthrough TO ROCK, observed steps 65. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 48 of 130: Command verb TO ($4A); noun ROCK/LEDG/GRIP ($2C).
; Requires ALL: current room is 15 (MINING GROUND); object 7 (ROPE) is in the room, held or worn.
; On pass: ACTIONS_TIE_LOOSE_ROPE_TO_ROCK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TIE_LOOSE_ROPE_TO_ROCK:
    DB TOKEN_TO,TOKEN_ROCK_OR_LEDGE ; 8EDE: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_AND_ROPE_HERE_OR_OWNED,ACTIONS_TIE_LOOSE_ROPE_TO_ROCK

; Accessible truck-side attachment can be completed with TO ROCK.
; Command rule 49 of 130: Command verb TO ($4A); noun ROCK/LEDG/GRIP ($2C).
; Requires ALL: current room is 15 (MINING GROUND); object 36 (ROPE ATTACHED TO TRUCK) is in the
; room, held or worn.
; On pass: ACTIONS_JOIN_TRUCK_ROPE_TO_ROCK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_JOIN_TRUCK_ROPE_TO_ROCK:
    DB TOKEN_TO,TOKEN_ROCK_OR_LEDGE ; 8EE4: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_ROPE_ON_TRUCK_ACCESSIBLE,ACTIONS_JOIN_TRUCK_ROPE_TO_ROCK

; Accessible loose rope selects the truck-first action list. DROP must succeed before the attachment appears.
; Command rule 50 of 130: Command verb TO ($4A); noun TRUC ($2F).
; Requires ALL: current room is 15 (MINING GROUND); object 7 (ROPE) is in the room, held or worn.
; On pass: ACTIONS_TIE_LOOSE_ROPE_TO_TRUCK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TIE_LOOSE_ROPE_TO_TRUCK:
    DB TOKEN_TO,TOKEN_TRUCK ; 8EEA: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_ROPE_ACCESSIBLE,ACTIONS_TIE_LOOSE_ROPE_TO_TRUCK

; Accessible rock-side attachment can be completed with TO TRUCK. Walkthrough TO TRUCK, observed steps 67. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 51 of 130: Command verb TO ($4A); noun TRUC ($2F).
; Requires ALL: current room is 15 (MINING GROUND); object 22 (ROPE ATTACHED TO A ROCK) is in the
; room, held or worn.
; On pass: ACTIONS_JOIN_ROCK_ROPE_TO_TRUCK. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_JOIN_ROCK_ROPE_TO_TRUCK:
    DB TOKEN_TO,TOKEN_TRUCK ; 8EF0: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_ROPE_ON_ROCK_ACCESSIBLE,ACTIONS_JOIN_ROCK_ROPE_TO_TRUCK

; Pressing the pedal with the engine stopped prints a response without moving the rock.
; Command rule 52 of 130: Command verb PUSH/PRES/TURN ($0F); noun PEDA ($31).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; zero.
; On pass: ACTIONS_REPORT_UNPOWERED_PEDAL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_PRESS_PEDAL_WITH_ENGINE_OFF:
    DB TOKEN_PUSH,TOKEN_PEDAL ; 8EF6: verb, noun ($FF=wildcard)
    DW COND_IN_TRUCK_ENGINE_RUNNING_CLEAR,ACTIONS_REPORT_UNPOWERED_PEDAL

; The running truck moves and stops in the narration. The tunnel remains blocked.
; Command rule 53 of 130: Command verb PUSH/PRES/TURN ($0F); noun PEDA ($31).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; nonzero; variable 8 (ROCK_TRUCK_ROPE_CONNECTED) is zero.
; On pass: ACTIONS_REPORT_TRUCK_MOVEMENT_WITHOUT_ROPE. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_PRESS_PEDAL_WITHOUT_JOINED_ROPE:
    DB TOKEN_PUSH,TOKEN_PEDAL ; 8EFC: verb, noun ($FF=wildcard)
    DW COND_IN_TRUCK_ENGINE_RUNNING_SET_ROPE_CONNECTED_CLEAR,ACTIONS_REPORT_TRUCK_MOVEMENT_WITHOUT_ROPE

; The engine and rope flags must both be set. The action latches the newly clear tunnel. Walkthrough PUSH PEDAL, observed steps 70. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 54 of 130: Command verb PUSH/PRES/TURN ($0F); noun PEDA ($31).
; Requires ALL: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is
; nonzero; variable 8 (ROCK_TRUCK_ROPE_CONNECTED) is nonzero.
; On pass: ACTIONS_PULL_TRUCK_TUNNEL_ROCK_AWAY. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_PULL_ROCK_WITH_TRUCK:
    DB TOKEN_PUSH,TOKEN_PEDAL ; 8F02: verb, noun ($FF=wildcard)
    DW COND_IN_TRUCK_ENGINE_RUNNING_SET_ROPE_CONNECTED_SET,ACTIONS_PULL_TRUCK_TUNNEL_ROCK_AWAY

; South from the mining ground reports hitting the rock while the tunnel flag is clear.
; Command rule 55 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is zero.
; On pass: ACTIONS_REPORT_TUNNEL_ROCK_BLOCKAGE. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SOUTH_BLOCKED_BY_TUNNEL_ROCK:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F08: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_CLEAR,ACTIONS_REPORT_TUNNEL_ROCK_BLOCKAGE

; Game rule decoded from the ordered rule table.
; Command rule 56 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is zero.
; On pass: ACTIONS_REPORT_TUNNEL_ROCK_BLOCKAGE. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8F08.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_SOUT_S_ANY_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_8F0E:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F0E: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_CLEAR,ACTIONS_REPORT_TUNNEL_ROCK_BLOCKAGE

; South from the mining ground reaches room 16 with the tunnel flag set. Walkthrough SOUTH, observed steps 72. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 57 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is nonzero.
; On pass: ACTIONS_ENTER_CLEARED_ROCK_TUNNEL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ENTER_CLEARED_ROCK_TUNNEL:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F14: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_AND_TUNNEL_ROCK_CLEARED_SET_AT_9171,ACTIONS_ENTER_CLEARED_ROCK_TUNNEL

; Game rule decoded from the ordered rule table.
; Command rule 58 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is nonzero.
; On pass: ACTIONS_ENTER_CLEARED_ROCK_TUNNEL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8F14.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_SOUT_S_ANY_IN_MINING_GROUND_AND_TUNNEL_ROCK_CLEARED_8F1A:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F1A: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_AND_TUNNEL_ROCK_CLEARED_SET_AT_9171,ACTIONS_ENTER_CLEARED_ROCK_TUNNEL

; Game rule decoded from the ordered rule table.
; Command rule 59 of 130: Command verb READ/LOOK ($18); noun SIGN ($45).
; Requires ALL: current room is 16 (ROCK TUNNEL).
; On pass: ACTIONS_SAY_IT_SAYS_DANGER_BELOW_936C. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_SIGN_IN_ROCK_TUNNEL_8F20:
    DB TOKEN_READ_OR_LOOK,TOKEN_SIGN ; 8F20: verb, noun ($FF=wildcard)
    DW COND_IN_ROCK_TUNNEL,ACTIONS_SAY_IT_SAYS_DANGER_BELOW_936C

; Walkthrough SWITCH SWITCH, observed steps 84. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 60 of 130: Command verb FLIC/SWIT/ROTA ($1C); noun FLIC/SWIT/ROTA ($1C).
; Requires ALL: current room is 34 (CONTROL HUT); variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) is
; nonzero.
; On pass: ACTIONS_93AE_SWITCH_SWITCH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8F26_SWITCH_SWITCH:
    DB TOKEN_SWITCH,TOKEN_SWITCH ; 8F26: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT_AND_LANDING_LIGHT_EXPLOSIVE_ARMED_SET,ACTIONS_93AE_SWITCH_SWITCH

; With control switch object 12 accessible, toggle switch positions and the intact bulb pair. Walkthrough SWITCH SWITCH, observed steps 78. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 61 of 130: Command verb FLIC/SWIT/ROTA ($1C); noun FLIC/SWIT/ROTA ($1C).
; Requires ALL: current room is 34 (CONTROL HUT); object 12 (CONTROL SWITCH 12) is in the room,
; held or worn.
; On pass: ACTIONS_SWAP_SWITCH_AND_INTACT_BULB_STATES. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TOGGLE_LANDING_SWITCH_FROM_ON:
    DB TOKEN_SWITCH,TOKEN_SWITCH ; 8F2C: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT_AND_CONTROL_SWITCH_12_HERE_OR_OWNED,ACTIONS_SWAP_SWITCH_AND_INTACT_BULB_STATES

; With control switch object 13 accessible, use the same pair swap in reverse.
; Command rule 62 of 130: Command verb FLIC/SWIT/ROTA ($1C); noun FLIC/SWIT/ROTA ($1C).
; Requires ALL: current room is 34 (CONTROL HUT); object 13 (CONTROL SWITCH 13) is in the room,
; held or worn.
; On pass: ACTIONS_SWAP_SWITCH_AND_INTACT_BULB_STATES. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TOGGLE_LANDING_SWITCH_FROM_OFF:
    DB TOKEN_SWITCH,TOKEN_SWITCH ; 8F32: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT_CONTROL_SWITCH_13_ACCESSIBLE,ACTIONS_SWAP_SWITCH_AND_INTACT_BULB_STATES

; Replace intact lit bulb object 14 with live socket object 38.
; Command rule 63 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun
; ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 14 (LANDING LIGHT ON) is in the
; room, held or worn.
; On pass: ACTIONS_REPLACE_LIT_BULB_WITH_LIVE_SOCKET. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REMOVE_LIT_LANDING_BULB:
    DB TOKEN_DROP,TOKEN_LANDING_LIGHT_OR_BULB ; 8F38: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LANDING_LIGHT_ON_ACCESSIBLE,ACTIONS_REPLACE_LIT_BULB_WITH_LIVE_SOCKET

; Replace intact unlit bulb object 15 with unpowered socket object 39. Walkthrough REMOVE BULB, observed steps 80. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 64 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun
; ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 15 (LANDING LIGHT OFF) is in the
; room, held or worn.
; On pass: ACTIONS_REPLACE_UNLIT_BULB_WITH_UNPOWERED_SOCKET. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REMOVE_UNLIT_LANDING_BULB:
    DB TOKEN_DROP,TOKEN_LANDING_LIGHT_OR_BULB ; 8F3E: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_CLEARING_AND_LANDING_LIGHT_OFF_HERE_OR_OWNED,ACTIONS_REPLACE_UNLIT_BULB_WITH_UNPOWERED_SOCKET

; Later switch row requires socket 38 accessible in room 34. Ordinary bulb removal puts the socket in room 32 and leaves the earlier switch row available.
; Command rule 65 of 130: Command verb FLIC/SWIT/ROTA ($1C); noun FLIC/SWIT/ROTA ($1C).
; Requires ALL: current room is 34 (CONTROL HUT); object 38 (LANDING LIGHT ATTACHMENT 38) is in
; the room, held or worn.
; On pass: ACTIONS_REPLACE_LIVE_SOCKET_WITH_UNPOWERED_SOCKET. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TRY_SWITCH_LIVE_SOCKET:
    DB TOKEN_SWITCH,TOKEN_SWITCH ; 8F44: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT_LIGHT_ATTACHMENT_38_ACCESSIBLE,ACTIONS_REPLACE_LIVE_SOCKET_WITH_UNPOWERED_SOCKET

; Later switch row requires socket 39 accessible in room 34. The standard switch rows precede it.
; Command rule 66 of 130: Command verb FLIC/SWIT/ROTA ($1C); noun FLIC/SWIT/ROTA ($1C).
; Requires ALL: current room is 34 (CONTROL HUT); object 39 (LANDING LIGHT ATTACHMENT 39) is in
; the room, held or worn.
; On pass: ACTIONS_REPLACE_UNPOWERED_SOCKET_WITH_LIVE_SOCKET. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_TRY_SWITCH_UNPOWERED_SOCKET:
    DB TOKEN_SWITCH,TOKEN_SWITCH ; 8F4A: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT_LIGHT_ATTACHMENT_39_ACCESSIBLE,ACTIONS_REPLACE_UNPOWERED_SOCKET_WITH_LIVE_SOCKET

; Game rule decoded from the ordered rule table.
; Command rule 67 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun PLAS/EXPL/DYNA
; ($35).
; Requires ALL: current room is 32 (LANDING CLEARING); object 9 (PLASTIC EXPLOSIVE) is in the
; room, held or worn.
; On pass: ACTIONS_939A_INSERT_EXPLOSIVE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_PLAS_EXPL_DYNA_IN_8F50:
    DB TOKEN_DROP,TOKEN_EXPLOSIVE ; 8F50: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_EXPLOSIVE_ACCESSIBLE,ACTIONS_939A_INSERT_EXPLOSIVE

; Walkthrough INSERT EXPLOSIVE, observed steps 81. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 68 of 130: Command verb INSE ($1D); noun PLAS/EXPL/DYNA ($35).
; Requires ALL: current room is 32 (LANDING CLEARING); object 9 (PLASTIC EXPLOSIVE) is in the
; room, held or worn.
; On pass: ACTIONS_939A_INSERT_EXPLOSIVE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8F56_INSERT_EXPLOSIVE:
    DB TOKEN_INSERT,TOKEN_EXPLOSIVE ; 8F56: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_EXPLOSIVE_ACCESSIBLE_AT_919C,ACTIONS_939A_INSERT_EXPLOSIVE

; Game rule decoded from the ordered rule table.
; Command rule 69 of 130: Command verb INTO ($4B); noun ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 14 (LANDING LIGHT ON) is in the
; room, held or worn.
; On pass: ACTIONS_SAY_I_CAN_T_THE_BULB_IS_IN_THE_WAY_939D. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INTO_ATTA_LAND_LIGH_BULB_IN_LANDING_AREA_LANDING_8F5C:
    DB TOKEN_INTO,TOKEN_LANDING_LIGHT_OR_BULB ; 8F5C: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LANDING_LIGHT_ON_ACCESSIBLE_AT_91A1,ACTIONS_SAY_I_CAN_T_THE_BULB_IS_IN_THE_WAY_939D

; Game rule decoded from the ordered rule table.
; Command rule 70 of 130: Command verb INTO ($4B); noun ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 15 (LANDING LIGHT OFF) is in the
; room, held or worn.
; On pass: ACTIONS_SAY_I_CAN_T_THE_BULB_IS_IN_THE_WAY_939D. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INTO_ATTA_LAND_LIGH_BULB_IN_LANDING_AREA_LANDING_8F62:
    DB TOKEN_INTO,TOKEN_LANDING_LIGHT_OR_BULB ; 8F62: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LANDING_LIGHT_OFF_ACCESSIBLE,ACTIONS_SAY_I_CAN_T_THE_BULB_IS_IN_THE_WAY_939D

; Game rule decoded from the ordered rule table.
; Command rule 71 of 130: Command verb INTO ($4B); noun TIE/FIX ($1A).
; Requires ALL: current room is 32 (LANDING CLEARING); object 38 (LANDING LIGHT ATTACHMENT 38) is
; in the room, held or worn.
; On pass: ACTIONS_SAY_THERE_IS_AN_ENORMOUS_EXPLOSION_AS_THE_93A0. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INTO_TIE_FIX_IN_LANDING_AREA_LIGHT_ATTACHMENT_38_8F68:
    DB TOKEN_INTO,TOKEN_TIE ; 8F68: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_38_ACCESSIBLE,ACTIONS_SAY_THERE_IS_AN_ENORMOUS_EXPLOSION_AS_THE_93A0

; Game rule decoded from the ordered rule table.
; Command rule 72 of 130: Command verb INTO ($4B); noun ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 38 (LANDING LIGHT ATTACHMENT 38) is
; in the room, held or worn.
; On pass: ACTIONS_SAY_THERE_IS_AN_ENORMOUS_EXPLOSION_AS_THE_93A0. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INTO_ATTA_LAND_LIGH_BULB_IN_LANDING_AREA_LIGHT_8F6E:
    DB TOKEN_INTO,TOKEN_LANDING_LIGHT_OR_BULB ; 8F6E: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_38_ACCESSIBLE,ACTIONS_SAY_THERE_IS_AN_ENORMOUS_EXPLOSION_AS_THE_93A0

; Game rule decoded from the ordered rule table.
; Command rule 73 of 130: Command verb INTO ($4B); noun TIE/FIX ($1A).
; Requires ALL: current room is 32 (LANDING CLEARING); object 39 (LANDING LIGHT ATTACHMENT 39) is
; in the room, held or worn.
; On pass: ACTIONS_93A3_INTO_LIGHT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_INTO_TIE_FIX_IN_LANDING_AREA_LIGHT_ATTACHMENT_39_8F74:
    DB TOKEN_INTO,TOKEN_TIE ; 8F74: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_39_ACCESSIBLE,ACTIONS_93A3_INTO_LIGHT

; Walkthrough INTO LIGHT, observed steps 82. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 74 of 130: Command verb INTO ($4B); noun ATTA/LAND/LIGH/BULB ($39).
; Requires ALL: current room is 32 (LANDING CLEARING); object 39 (LANDING LIGHT ATTACHMENT 39) is
; in the room, held or worn.
; On pass: ACTIONS_93A3_INTO_LIGHT. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8F7A_INTO_LIGHT:
    DB TOKEN_INTO,TOKEN_LANDING_LIGHT_OR_BULB ; 8F7A: verb, noun ($FF=wildcard)
    DW COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_39_ACCESSIBLE,ACTIONS_93A3_INTO_LIGHT

; With the torch held or worn, SHINE TORCH asks for a target. It does not store a pending-command flag. Walkthrough SHINE TORCH, observed steps 89. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 75 of 130: Command verb SHIN/POIN ($1E); noun PEN/TORC ($3C).
; Requires ALL: current room is 38 (METAL PLATFORM); object 19 (PEN LIGHT TORCH) is held or worn.
; On pass: ACTIONS_ASK_TORCH_TARGET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SHINE_TORCH_ON_METAL_PLATFORM:
    DB TOKEN_SHINE,TOKEN_TORCH ; 8F80: verb, noun ($FF=wildcard)
    DW COND_AT_METAL_PLATFORM_WITH_TORCH_CARRIED,ACTIONS_ASK_TORCH_TARGET

; INTO HOLE checks the room and held-or-worn torch directly. No earlier SHINE command is required by its condition. Walkthrough INTO HOLE, observed steps 90. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 76 of 130: Command verb INTO ($4B); noun SMAL/HOLE ($3B).
; Requires ALL: current room is 38 (METAL PLATFORM); object 19 (PEN LIGHT TORCH) is held or worn.
; On pass: ACTIONS_OPEN_PANEL_DOOR. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SHINE_TORCH_IN_PANEL_HOLE:
    DB TOKEN_INTO,TOKEN_PANEL_HOLE ; 8F86: verb, noun ($FF=wildcard)
    DW COND_AT_METAL_PLATFORM_WITH_TORCH_CARRIED,ACTIONS_OPEN_PANEL_DOOR

; SOUTH from the platform requires the door object to be accessible. It does not require keeping the torch. Walkthrough SOUTH, observed steps 91. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 77 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 38 (METAL PLATFORM); object 41 (DOOR TO SOUTH) is in the room,
; held or worn.
; On pass: ACTIONS_ENTER_MAIN_CORRIDOR. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ENTER_MAIN_CORRIDOR_THROUGH_PANEL_DOOR:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F8C: verb, noun ($FF=wildcard)
    DW COND_PLATFORM_DOOR_ACCESSIBLE,ACTIONS_ENTER_MAIN_CORRIDOR

; Game rule decoded from the ordered rule table.
; Command rule 78 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 38 (METAL PLATFORM); object 41 (DOOR TO SOUTH) is in the room,
; held or worn.
; On pass: ACTIONS_ENTER_MAIN_CORRIDOR. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; Byte-identical to the preceding rule at $8F8C.
; The earlier rule tests the same state and its actions leave the current scan on a match.
RULE_SOUT_S_ANY_PLATFORM_DOOR_ACCESSIBLE_8F92:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 8F92: verb, noun ($FF=wildcard)
    DW COND_PLATFORM_DOOR_ACCESSIBLE,ACTIONS_ENTER_MAIN_CORRIDOR

; NO at the combination offer marks the question answered without arming an attempt.
; Command rule 79 of 130: Command verb NO ($4F); noun ANY ($FF).
; Requires ALL: current room is 41 (SAFE ROOM); variable 12 (SAFE_PROMPT_HANDLED) is zero.
; On pass: ACTIONS_DECLINE_SAFE_COMBINATION. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DECLINE_SAFE_COMBINATION:
    DB TOKEN_NO,RULE_ANY_TOKEN ; 8F98: verb, noun ($FF=wildcard)
    DW COND_IN_SAFE_ROOM_AND_SAFE_PROMPT_HANDLED_CLEAR_AT_91C4,ACTIONS_DECLINE_SAFE_COMBINATION

; YES at the combination offer requests the four digits and starts an attempt at the next prompt. Walkthrough YES, observed steps 94. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 80 of 130: Command verb YES/Y ($49); noun ANY ($FF).
; Requires ALL: current room is 41 (SAFE ROOM); variable 12 (SAFE_PROMPT_HANDLED) is zero.
; On pass: ACTIONS_START_SAFE_COMBINATION_ATTEMPT. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ACCEPT_SAFE_COMBINATION:
    DB TOKEN_YES,RULE_ANY_TOKEN ; 8F9E: verb, noun ($FF=wildcard)
    DW COND_IN_SAFE_ROOM_AND_SAFE_PROMPT_HANDLED_CLEAR_AT_91C4,ACTIONS_START_SAFE_COMBINATION_ATTEMPT

; The 2709 token opens the safe only while a combination attempt is pending in room 41. Walkthrough 2709, observed steps 95. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 81 of 130: Command verb 2709 ($22); noun ANY ($FF).
; Requires ALL: current room is 41 (SAFE ROOM); variable 13 (SAFE_COMBINATION_PENDING) is nonzero.
; On pass: ACTIONS_OPEN_SAFE_WITH_CORRECT_COMBINATION. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ENTER_CORRECT_SAFE_COMBINATION:
    DB TOKEN_SAFE_COMBINATION_2709,RULE_ANY_TOKEN ; 8FA4: verb, noun ($FF=wildcard)
    DW COND_IN_SAFE_ROOM_AND_SAFE_COMBINATION_PENDING_SET,ACTIONS_OPEN_SAFE_WITH_CORRECT_COMBINATION

; OPEN BRIEFCASE while carried exposes the loose plans and the empty open case.
; Command rule 82 of 130: Command verb PULL/OPEN ($10); noun BRIE ($3F).
; Requires ALL: object 23 (BRIEFCASE) is held or worn.
; On pass: ACTIONS_OPEN_BRIEFCASE_AND_REVEAL_PLANS. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_OPEN_HELD_BRIEFCASE:
    DB TOKEN_PULL_OR_OPEN,TOKEN_BRIEFCASE ; 8FAA: verb, noun ($FF=wildcard)
    DW COND_BRIEFCASE_CARRIED,ACTIONS_OPEN_BRIEFCASE_AND_REVEAL_PLANS

; Tests accessibility of loose plans and open briefcase. Both DROP actions must succeed to complete repacking, which requires ownership of the open case despite no decoded action placing it in inventory.
; Command rule 83 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun SECR/PLAN ($40).
; Requires ALL: object 24 (SECRET PLANS) is in the room, held or worn; object 46 (OPEN BRIEFCASE)
; is in the room, held or worn.
; On pass: ACTIONS_REPACK_PLANS_IN_BRIEFCASE. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REPACK_PLANS_IN_BRIEFCASE:
    DB TOKEN_DROP,TOKEN_SECRET_PLANS ; 8FB0: verb, noun ($FF=wildcard)
    DW COND_SECRET_PLANS_ACCESSIBLE_OPEN_BRIEFCASE_ACCESSIBLE,ACTIONS_REPACK_PLANS_IN_BRIEFCASE

; Game rule decoded from the ordered rule table.
; Command rule 84 of 130: Command verb READ/LOOK ($18); noun SECR/PLAN ($40).
; Requires ALL: object 24 (SECRET PLANS) is in the room, held or worn.
; On pass: ACTIONS_SAY_THEY_DESCRIBES_PLANS_FOR_A_MASSIVE_INVASION_9400. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_SECR_PLAN_SECRET_PLANS_ACCESSIBLE_8FB6:
    DB TOKEN_READ_OR_LOOK,TOKEN_SECRET_PLANS ; 8FB6: verb, noun ($FF=wildcard)
    DW COND_SECRET_PLANS_ACCESSIBLE,ACTIONS_SAY_THEY_DESCRIBES_PLANS_FOR_A_MASSIVE_INVASION_9400

; Walkthrough SHOOT COLONEL, observed steps 98. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 85 of 130: Command verb SHOO/KILL/AT ($20); noun COLO/WORK ($42).
; Requires ALL: current room is 42 (OFFICE); object 20 (GUN) is held or worn; object 26 (COLONEL
; WORKING) is in the room, held or worn.
; On pass: ACTIONS_9403_SHOOT_COLONEL. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8FBC_SHOOT_COLONEL:
    DB TOKEN_SHOOT_OR_KILL,TOKEN_COLONEL ; 8FBC: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE_GUN_CARRIED_LIVE_COLONEL_ACCESSIBLE,ACTIONS_9403_SHOOT_COLONEL

; Walkthrough OPEN CUPBOARD, observed steps 99. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 86 of 130: Command verb PULL/OPEN ($10); noun CUPB ($21).
; Requires ALL: current room is 42 (OFFICE); object 29 (CUPBOARD) is in the room, held or worn.
; On pass: ACTIONS_940A_OPEN_CUPBOARD. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8FC2_OPEN_CUPBOARD:
    DB TOKEN_PULL_OR_OPEN,TOKEN_CUPBOARD ; 8FC2: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE_AND_CUPBOARD_HERE_OR_OWNED,ACTIONS_940A_OPEN_CUPBOARD

; Walkthrough GET JACKET, observed steps 100. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 87 of 130: Command verb GET/PICK/TAKE ($0D); noun JACK/COAT ($50).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_9411_GET_JACKET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8FC8_GET_JACKET:
    DB TOKEN_GET,TOKEN_JACKET ; 8FC8: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91EC,ACTIONS_9411_GET_JACKET

; Walkthrough WEAR JACKET, observed steps 101. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 88 of 130: Command verb WEAR/STRA ($11); noun JACK/COAT ($50).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_9414_WEAR_JACKET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_8FCE_WEAR_JACKET:
    DB TOKEN_WEAR,TOKEN_JACKET ; 8FCE: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91EC,ACTIONS_9414_WEAR_JACKET

; Game rule decoded from the ordered rule table.
; Command rule 89 of 130: Command verb SHOO/KILL/AT ($20); noun PARO/GUAR ($29).
; Requires ALL: current room is 42 (OFFICE).
; On pass: ACTIONS_DESTROY_GUARD_27_9419. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SHOO_KILL_AT_PARO_GUAR_IN_OFFICE_AT_91ED_8FD4:
    DB TOKEN_SHOOT_OR_KILL,TOKEN_GUARD ; 8FD4: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE_AT_91ED,ACTIONS_DESTROY_GUARD_27_9419

; Requires the live operator accessible in room 48. That object starts in room 45 and the decoded actions affecting it only destroy it.
; Command rule 90 of 130: Command verb SHOO/KILL/AT ($20); noun FLIG/OPER ($43).
; Requires ALL: current room is 48 (AIR ABOVE VOLCANO); object 28 (FLIGHT OPERATOR) is in the
; room, held or worn.
; On pass: ACTIONS_SHOOT_FLIGHT_OPERATOR. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SHOOT_FLIGHT_OPERATOR:
    DB TOKEN_SHOOT_OR_KILL,TOKEN_FLIGHT_OPERATOR ; 8FDA: verb, noun ($FF=wildcard)
    DW COND_IN_AIR_ABOVE_VOLCANO_FLIGHT_OPERATOR_ACCESSIBLE,ACTIONS_SHOOT_FLIGHT_OPERATOR

; Starting the helicopter after the operator was removed selects the fatal closed-ceiling sequence.
; Command rule 91 of 130: Command verb PUSH/PRES/TURN ($0F); noun DOOR/LEVE ($24).
; Requires ALL: variable 16 (FLIGHT_OPERATOR_REMOVED) is nonzero; current room is 60 (HELICOPTER).
; On pass: ACTIONS_HELICOPTER_CEILING_CRASH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_START_HELICOPTER_CEILING_CRASH:
    DB TOKEN_PUSH,TOKEN_DOOR_OR_LEVER ; 8FE0: verb, noun ($FF=wildcard)
    DW COND_HELICOPTER_OPERATOR_REMOVED,ACTIONS_HELICOPTER_CEILING_CRASH

; With the operator-removal flag clear, starting the helicopter reports the ceiling opening and moves to room 48. Walkthrough PUSH LEVER, observed steps 108. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 92 of 130: Command verb PUSH/PRES/TURN ($0F); noun DOOR/LEVE ($24).
; Requires ALL: variable 16 (FLIGHT_OPERATOR_REMOVED) is zero; current room is 60 (HELICOPTER).
; On pass: ACTIONS_HELICOPTER_TAKEOFF. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_START_HELICOPTER_TAKEOFF:
    DB TOKEN_PUSH,TOKEN_DOOR_OR_LEVER ; 8FE6: verb, noun ($FF=wildcard)
    DW COND_HELICOPTER_OPERATOR_FLAG_CLEAR,ACTIONS_HELICOPTER_TAKEOFF

; Game rule decoded from the ordered rule table.
; Command rule 93 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun MATC/SPAR ($13).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_MATCH_9431. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_MATC_SPAR_ALWAYS_AT_8FEC:
    DB TOKEN_DROP,TOKEN_MATCH ; 8FEC: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_MATCH_9431

; Game rule decoded from the ordered rule table.
; Command rule 94 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun BRAN/STIC ($2E).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_BRANCH_9434. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_BRAN_STIC_ALWAYS_AT_8FF2:
    DB TOKEN_DROP,TOKEN_BRANCH ; 8FF2: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_BRANCH_9434

; Game rule decoded from the ordered rule table.
; Command rule 95 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun ROPE ($33).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_ROPE_9437. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_ROPE_ALWAYS_AT_91FF_8FF8:
    DB TOKEN_DROP,TOKEN_ROPE ; 8FF8: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_ROPE_9437

; Game rule decoded from the ordered rule table.
; Command rule 96 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun PLAS/EXPL/DYNA
; ($35).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_PLASTIC_EXPLOSIVE_943A. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_PLAS_EXPL_DYNA_ALWAYS_8FFE:
    DB TOKEN_DROP,TOKEN_EXPLOSIVE ; 8FFE: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_PLASTIC_EXPLOSIVE_943A

; Game rule decoded from the ordered rule table.
; Command rule 97 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun LUCK/BEAD ($28).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_LUCKY_BEADS_943D. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_LUCK_BEAD_ALWAYS_AT_9004:
    DB TOKEN_DROP,TOKEN_BEADS ; 9004: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_LUCKY_BEADS_943D

; Game rule decoded from the ordered rule table.
; Command rule 98 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun PEN/TORC ($3C).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_PEN_LIGHT_TORCH_9440. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_PEN_TORC_ALWAYS_AT_91FF_900A:
    DB TOKEN_DROP,TOKEN_TORCH ; 900A: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_PEN_LIGHT_TORCH_9440

; Game rule decoded from the ordered rule table.
; Command rule 99 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun GUN ($3D).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_GUN_9443. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_GUN_ALWAYS_AT_91FF_9010:
    DB TOKEN_DROP,TOKEN_GUN ; 9010: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_GUN_9443

; Game rule decoded from the ordered rule table.
; Command rule 100 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun KNIF ($2A).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_KNIFE_9446. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_PUT_UNST_REMO_REPL_UNSC_KNIF_ALWAYS_AT_91FF_9016:
    DB TOKEN_DROP,TOKEN_KNIFE ; 9016: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_KNIFE_9446

; Unconditionally selects the closed-case DROP for this token pair. Success and rejection both hand control to automatic rules, shadowing the later open-case row.
; Command rule 101 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun BRIE ($3F).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_BRIEFCASE_9449. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_CLOSED_BRIEFCASE:
    DB TOKEN_DROP,TOKEN_BRIEFCASE ; 901C: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_BRIEFCASE_9449

; Ordinary loose-plan drop if the earlier repack condition fails. A rejection inside the repack actions does not reach this fallback.
; Command rule 102 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun SECR/PLAN ($40).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_SECRET_PLANS_944C. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_DROP_LOOSE_PLANS_FALLBACK:
    DB TOKEN_DROP,TOKEN_SECRET_PLANS ; 9022: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_SECRET_PLANS_944C

; Room 48 version of REMOVE JACKET. Matches before the general drop rule. MCP traced it after taking off with the jacket still worn.
; Command rule 103 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun JACK/COAT ($50).
; Requires ALL: current room is 48 (AIR ABOVE VOLCANO).
; On pass: ACTIONS_JETTISON_COLONELS_JACKET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_JETTISON_JACKET_ABOVE_VOLCANO:
    DB TOKEN_DROP,TOKEN_JACKET ; 9028: verb, noun ($FF=wildcard)
    DW COND_IN_AIR_ABOVE_VOLCANO_AT_9200,ACTIONS_JETTISON_COLONELS_JACKET

; Walkthrough REMOVE JACKET, observed steps 107. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 104 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun JACK/COAT ($50).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_9454_REMOVE_JACKET. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_902E_REMOVE_JACKET:
    DB TOKEN_DROP,TOKEN_JACKET ; 902E: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_9454_REMOVE_JACKET

; Game rule decoded from the ordered rule table.
; Command rule 105 of 130: Command verb ATTA/LAND/LIGH/BULB ($39); noun MATC/SPAR ($13).
; Requires ALL: object 3 (MATCH) is held or worn.
; On pass: ACTIONS_SAY_IT_LIGHTS_AND_THEN_DIES_9457. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_ATTA_LAND_LIGH_BULB_MATC_SPAR_MATCH_CARRIED_9034:
    DB TOKEN_LANDING_LIGHT_OR_BULB,TOKEN_MATCH ; 9034: verb, noun ($FF=wildcard)
    DW COND_MATCH_CARRIED,ACTIONS_SAY_IT_LIGHTS_AND_THEN_DIES_9457

; Uses the same tokens as the earlier unconditional closed-case DROP at $901C. The earlier action list leaves the command scan on either outcome.
; Command rule 106 of 130: Command verb DROP/PUT/UNST/REMO/REPL/UNSC ($0E); noun BRIE ($3F).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_DROP_OPEN_BRIEFCASE_945E. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
; The earlier rule at $901C matches these tokens without conditions and leaves the scan.
RULE_DROP_OPEN_BRIEFCASE_SHADOWED:
    DB TOKEN_DROP,TOKEN_BRIEFCASE ; 903A: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_91FF,ACTIONS_DROP_OPEN_BRIEFCASE_945E

; QUIT or its aliases open the save prompt. Declining save enters the retry flow, confirmed with MCP keyboard input.
; Command rule 107 of 130: Command verb QUIT/STOP/ABOR ($4E); noun ANY ($FF).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_OPEN_QUIT_PROMPTS. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_QUIT_GAME:
    DB TOKEN_QUIT,RULE_ANY_TOKEN ; 9040: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_9206,ACTIONS_OPEN_QUIT_PROMPTS

; Game rule decoded from the ordered rule table.
; Command rule 108 of 130: Command verb CORN ($26); noun ANY ($FF).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE).
; On pass: ACTIONS_SAY_I_VE_HIT_MY_HEAD_ON_THE_FUSELAGE_920B. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_CORN_ANY_IN_AIRCRAFT_WRECKAGE_9046:
    DB TOKEN_CORNER,RULE_ANY_TOKEN ; 9046: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE,ACTIONS_SAY_I_VE_HIT_MY_HEAD_ON_THE_FUSELAGE_920B

; Game rule decoded from the ordered rule table.
; Command rule 109 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: object 5 (GUARD) is in the room, held or worn.
; On pass: ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_9211. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_SOUT_S_ANY_GUARD_ACCESSIBLE_904C:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 904C: verb, noun ($FF=wildcard)
    DW COND_GUARD_ACCESSIBLE,ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_9211

; Walkthrough SOUTH, observed steps 43. First statically eligible rule from pre-command RAM; no execution breakpoint trace claimed.
; Command rule 110 of 130: Command verb SOUT/S ($04); noun ANY ($FF).
; Requires ALL: current room is 25 (GUARDED CLEARING).
; On pass: ACTIONS_9217_SOUTH. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_9052_SOUTH:
    DB DIR_SOUTH,RULE_ANY_TOKEN ; 9052: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_CLEARING_AT_9214,ACTIONS_9217_SOUTH

; Game rule decoded from the ordered rule table.
; Command rule 111 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 0 (AIRCRAFT).
; On pass: ACTIONS_SAY_THE_PLANE_IS_ABOUT_TO_CRASH_921D. On mismatch or failed condition: try the
; next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_AIRCRAFT_AT_921A_9058:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9058: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_AT_921A,ACTIONS_SAY_THE_PLANE_IS_ABOUT_TO_CRASH_921D

; Game rule decoded from the ordered rule table.
; Command rule 112 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 59 (PARACHUTE BUNDLE).
; On pass: ACTIONS_SAY_THE_PARACHUTE_IS_SMOTHERING_ME_9223. On mismatch or failed condition: try
; the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_PARACHUTE_BUNDLE_AT_9220_905E:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 905E: verb, noun ($FF=wildcard)
    DW COND_IN_PARACHUTE_BUNDLE_AT_9220,ACTIONS_SAY_THE_PARACHUTE_IS_SMOTHERING_ME_9223

; Game rule decoded from the ordered rule table.
; Command rule 113 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE).
; On pass: ACTIONS_SAY_NO_SMOKING_9229. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_AIRCRAFT_WRECKAGE_AT_9226_9064:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9064: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE_AT_9226,ACTIONS_SAY_NO_SMOKING_9229

; Game rule decoded from the ordered rule table.
; Command rule 114 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 25 (GUARDED CLEARING).
; On pass: ACTIONS_SAY_DON_T_BE_A_HERO_922F. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_GUARDED_CLEARING_AT_922C_906A:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 906A: verb, noun ($FF=wildcard)
    DW COND_IN_GUARDED_CLEARING_AT_922C,ACTIONS_SAY_DON_T_BE_A_HERO_922F

; Game rule decoded from the ordered rule table.
; Command rule 115 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 22 (OPEN CLEARING).
; On pass: ACTIONS_SAY_KEEP_ON_TRUCKING_9235. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_OPEN_CLEARING_9070:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9070: verb, noun ($FF=wildcard)
    DW COND_IN_OPEN_CLEARING,ACTIONS_SAY_KEEP_ON_TRUCKING_9235

; Game rule decoded from the ordered rule table.
; Command rule 116 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 4 (GRASS PLAIN).
; On pass: ACTIONS_SAY_SHE_WANTS_A_PRESENT_923B. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_GRASS_PLAIN_9076:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9076: verb, noun ($FF=wildcard)
    DW COND_IN_GRASS_PLAIN,ACTIONS_SAY_SHE_WANTS_A_PRESENT_923B

; Game rule decoded from the ordered rule table.
; Command rule 117 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 29 (RIVER BANK).
; On pass: ACTIONS_SAY_THE_SEA_LOOKS_ROUGH_9241. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_RIVER_BANK_AT_923E_907C:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 907C: verb, noun ($FF=wildcard)
    DW COND_IN_RIVER_BANK_AT_923E,ACTIONS_SAY_THE_SEA_LOOKS_ROUGH_9241

; Game rule decoded from the ordered rule table.
; Command rule 118 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 35 (ROCKY SLOPE 35).
; On pass: ACTIONS_SAY_BE_CAREFULL_9247. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_ROCKY_SLOPE_35_9082:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9082: verb, noun ($FF=wildcard)
    DW COND_IN_ROCKY_SLOPE_35,ACTIONS_SAY_BE_CAREFULL_9247

; Game rule decoded from the ordered rule table.
; Command rule 119 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 45 (OPERATING ROOM).
; On pass: ACTIONS_SAY_DON_T_SHOOT_924D. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_OPERATING_ROOM_9088:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9088: verb, noun ($FF=wildcard)
    DW COND_IN_OPERATING_ROOM,ACTIONS_SAY_DON_T_SHOOT_924D

; Game rule decoded from the ordered rule table.
; Command rule 120 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: current room is 42 (OFFICE).
; On pass: ACTIONS_SAY_WASTE_HIM_9253. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_IN_OFFICE_AT_9250_908E:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 908E: verb, noun ($FF=wildcard)
    DW COND_IN_OFFICE_AT_9250,ACTIONS_SAY_WASTE_HIM_9253

; Game rule decoded from the ordered rule table.
; Command rule 121 of 130: Command verb HELP ($51); noun ANY ($FF).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_SAY_TRY_DRAWING_A_MAP_9257. On mismatch or failed condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_HELP_ANY_ALWAYS_AT_9256_9094:
    DB TOKEN_HELP,RULE_ANY_TOKEN ; 9094: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_9256,ACTIONS_SAY_TRY_DRAWING_A_MAP_9257

; Game rule decoded from the ordered rule table.
; Command rule 122 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 0 (AIRCRAFT).
; On pass: ACTIONS_SAY_I_SEE_THE_GROUND_APPROACHING_VERY_FAST_925D. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_AIRCRAFT_AT_925A_909A:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 909A: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_AT_925A,ACTIONS_SAY_I_SEE_THE_GROUND_APPROACHING_VERY_FAST_925D

; Game rule decoded from the ordered rule table.
; Command rule 123 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 58 (MID AIR).
; On pass: ACTIONS_SAY_I_SEE_THE_GROUND_APPROACHING_VERY_FAST_925D. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_MID_AIR_AT_9260_90A0:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90A0: verb, noun ($FF=wildcard)
    DW COND_IN_MID_AIR_AT_9260,ACTIONS_SAY_I_SEE_THE_GROUND_APPROACHING_VERY_FAST_925D

; Game rule decoded from the ordered rule table.
; Command rule 124 of 130: Command verb READ/LOOK ($18); noun CORN ($26).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE).
; On pass: ACTIONS_SAY_IT_S_TOO_DARK_I_CAN_T_SEE_ANYTHING_9266. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_CORN_IN_AIRCRAFT_WRECKAGE_AT_9263_90A6:
    DB TOKEN_READ_OR_LOOK,TOKEN_CORNER ; 90A6: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE_AT_9263,ACTIONS_SAY_IT_S_TOO_DARK_I_CAN_T_SEE_ANYTHING_9266

; Game rule decoded from the ordered rule table.
; Command rule 125 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 24 (AIRCRAFT WRECKAGE).
; On pass: ACTIONS_SAY_THERE_IS_A_DARK_CORNER_WHICH_LOOKS_9269. On mismatch or failed condition:
; try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_AIRCRAFT_WRECKAGE_AT_9263_90AC:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90AC: verb, noun ($FF=wildcard)
    DW COND_IN_AIRCRAFT_WRECKAGE_AT_9263,ACTIONS_SAY_THERE_IS_A_DARK_CORNER_WHICH_LOOKS_9269

; Game rule decoded from the ordered rule table.
; Command rule 126 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 15 (MINING GROUND).
; On pass: ACTIONS_SAY_THERE_SEEMS_TO_BE_A_MINE_SHAFT_UNDER_THE_ROCK_926F. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_MINING_GROUND_AT_926C_90B2:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90B2: verb, noun ($FF=wildcard)
    DW COND_IN_MINING_GROUND_AT_926C,ACTIONS_SAY_THERE_SEEMS_TO_BE_A_MINE_SHAFT_UNDER_THE_ROCK_926F

; Game rule decoded from the ordered rule table.
; Command rule 127 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 16 (ROCK TUNNEL).
; On pass: ACTIONS_SAY_THERE_IS_A_VERY_SHEER_SLOPE_GOING_DOWN_BE_9275. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_ROCK_TUNNEL_AT_9272_90B8:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90B8: verb, noun ($FF=wildcard)
    DW COND_IN_ROCK_TUNNEL_AT_9272,ACTIONS_SAY_THERE_IS_A_VERY_SHEER_SLOPE_GOING_DOWN_BE_9275

; Game rule decoded from the ordered rule table.
; Command rule 128 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: current room is 34 (CONTROL HUT).
; On pass: ACTIONS_SAY_THERE_IS_A_SIGN_ABOVE_THE_SWITCH_SAYING_927B. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_IN_CONTROL_HUT_90BE:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90BE: verb, noun ($FF=wildcard)
    DW COND_IN_CONTROL_HUT,ACTIONS_SAY_THERE_IS_A_SIGN_ABOVE_THE_SWITCH_SAYING_927B

; Game rule decoded from the ordered rule table.
; Command rule 129 of 130: Command verb READ/LOOK ($18); noun ANY ($FF).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_SAY_I_SEE_NOTHING_SPECIAL_927F. On mismatch or failed condition: try the next
; rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_READ_LOOK_ANY_ALWAYS_AT_927E_90C4:
    DB TOKEN_READ_OR_LOOK,RULE_ANY_TOKEN ; 90C4: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_927E,ACTIONS_SAY_I_SEE_NOTHING_SPECIAL_927F

; Game rule decoded from the ordered rule table.
; Command rule 130 of 130: Command verb REDE/R ($4D); noun ANY ($FF).
; Requires ALL: always passes (empty condition list).
; On pass: ACTIONS_FINISH_LIST_AND_ENTER_MAIN_TO_REDISPLAY_THE_THEN_9283. On mismatch or failed
; condition: try the next rule.
; A passing rule only stops the scan if its actions transfer control; $FF resumes at the following
; rule.
RULE_REDE_R_ANY_ALWAYS_AT_9282_90CA:
    DB TOKEN_REDESCRIBE,RULE_ANY_TOKEN ; 90CA: verb, noun ($FF=wildcard)
    DW COND_ALWAYS_AT_9282,ACTIONS_FINISH_LIST_AND_ENTER_MAIN_TO_REDISPLAY_THE_THEN_9283
    DB $00 ; 90D0: end of command rules
    DB $00 ; 90D1 .

; Condition list: current room equals zero; shared by GET and WEAR parachute rules. Condition list for inferred matching rule $8DC4; pre-command state passed at steps 1, 18. Condition list for inferred matching rule $8DCA; pre-command state passed at steps 2, 19. Tests: current room is 0 (AIRCRAFT).
COND_IN_AIRCRAFT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 90D2: CHK_ROOM
    DB RULE_LIST_END ; 90D4: end conditions

; Room 0 and PARACHUTE_EXIT_SAFE clear. Tests: current room is 0 (AIRCRAFT); variable 18 (PARACHUTE_EXIT_SAFE) is zero.
COND_UNSAFE_AIRCRAFT_EXIT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 90D5: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_PARACHUTE_EXIT_SAFE ; 90D7: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 90D9: end conditions

; Room 0 and PARACHUTE_EXIT_SAFE set. Condition list for inferred matching rule $8DD6; pre-command state passed at steps 3, 20. Tests: current room is 0 (AIRCRAFT); variable 18 (PARACHUTE_EXIT_SAFE) is nonzero.
COND_SAFE_AIRCRAFT_EXIT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 90DA: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_PARACHUTE_EXIT_SAFE ; 90DC: CHK_FLAG_SET
    DB RULE_LIST_END ; 90DE: end conditions

; Condition list: room 58. Condition list for inferred matching rule $8DDC; pre-command state passed at steps 4, 21. Tests: current room is 58 (MID AIR).
COND_IN_MID_AIR:
    DB COND_OP_ROOM,ROOM_ID_MID_AIR ; 90DF: CHK_ROOM
    DB RULE_LIST_END ; 90E1: end conditions

; Condition list: room 59. Condition list for inferred matching rule $8DE2; pre-command state passed at steps 5, 22. Tests: current room is 59 (PARACHUTE BUNDLE).
COND_IN_PARACHUTE_BUNDLE:
    DB COND_OP_ROOM,ROOM_ID_PARACHUTE_BUNDLE ; 90E2: CHK_ROOM
    DB RULE_LIST_END ; 90E4: end conditions

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_90E5:
    DB RULE_LIST_END ; 90E5: end conditions

; Condition bytecode referenced by rule table. Tests: object 35 (LARGE ROCK WITH AN INSET GRIP) is in the room, held or worn.
COND_LARGE_ROCK_WITH_AN_INSET_GRIP_ACCESSIBLE:
    DB COND_OP_HERE,OBJECT_ID_LARGE_ROCK_WITH_AN_INSET_GRIP ; 90E6: CHK_HERE
    DB RULE_LIST_END ; 90E8: end conditions

; Condition list for inferred matching rule $8DFA; pre-command state passed at steps 8, 25. Condition list for inferred matching rule $8E0C; pre-command state passed at steps 11, 28. Condition list for inferred matching rule $8E1E; pre-command state passed at steps 17, 34. Condition list for inferred matching rule $8E18; pre-command state passed at steps 41. Condition list for inferred matching rule $8E12; pre-command state passed at steps 42. Condition list for inferred matching rule $8E00; pre-command state passed at steps 50. Condition list for inferred matching rule $8E06; pre-command state passed at steps 73. Condition list for inferred matching rule $8E24; pre-command state passed at steps 96. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_90E9:
    DB RULE_LIST_END ; 90E9: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 24 (AIRCRAFT WRECKAGE); object 3 (MATCH) is in the room, held or worn.
COND_IN_AIRCRAFT_WRECKAGE_MATCH_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 90EA: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_MATCH ; 90EC: CHK_HERE
    DB RULE_LIST_END ; 90EE: end conditions

; Condition list for inferred matching rule $8E3C; pre-command state passed at steps 9, 26. Tests: current room is 24 (AIRCRAFT WRECKAGE); object 16 (LUCKY BEADS) is absent from room and inventory.
COND_IN_AIRCRAFT_WRECKAGE_AND_LUCKY_BEADS_ABSENT:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 90EF: CHK_ROOM
    DB COND_OP_AWAY,OBJECT_ID_LUCKY_BEADS ; 90F1: CHK_AWAY
    DB RULE_LIST_END ; 90F3: end conditions

; Condition list for inferred matching rule $8E42; pre-command state passed at steps 10, 27. Tests: object 16 (LUCKY BEADS) is absent from room and inventory; current room is 24 (AIRCRAFT WRECKAGE).
COND_LUCKY_BEADS_ABSENT_AND_IN_AIRCRAFT_WRECKAGE:
    DB COND_OP_AWAY,OBJECT_ID_LUCKY_BEADS ; 90F4: CHK_AWAY
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 90F6: CHK_ROOM
    DB RULE_LIST_END ; 90F8: end conditions

; Condition list for inferred matching rule $8E48; pre-command state passed at steps 16, 33. Tests: object 16 (LUCKY BEADS) is held or worn; current room is 4 (GRASS PLAIN); object 8 (NATIVE WOMAN) is in the room, held or worn.
COND_BEADS_CARRIED_IN_GRASS_PLAIN_WOMAN_ACCESSIBLE:
    DB COND_OP_HELD,OBJECT_ID_LUCKY_BEADS ; 90F9: CHK_HELD

; Condition bytecode referenced by rule table. Tests: current room is 4 (GRASS PLAIN); object 8 (NATIVE WOMAN) is in the room, held or worn.
COND_IN_GRASS_PLAIN_WOMAN_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_GRASS_PLAIN ; 90FB: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_NATIVE_WOMAN ; 90FD: CHK_HERE
    DB RULE_LIST_END ; 90FF: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 25 (GUARDED CLEARING).
COND_IN_GUARDED_CLEARING:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_CLEARING ; 9100: CHK_ROOM
    DB RULE_LIST_END ; 9102: end conditions

; Condition list for inferred matching rule $8E5A; pre-command state passed at steps 40. Tests: current room is 25 (GUARDED CLEARING); object 5 (GUARD) is in the room, held or worn.
COND_IN_GUARDED_CLEARING_AND_GUARD_HERE_OR_OWNED_AT_9103:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_CLEARING ; 9103: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_GUARD ; 9105: CHK_HERE
    DB RULE_LIST_END ; 9107: end conditions

; Condition list for inferred matching rule $8E60; pre-command state passed at steps 44. Tests: current room is 26 (GUARDS HUT).
COND_IN_GUARDS_HUT_AT_9108:
    DB COND_OP_ROOM,ROOM_ID_GUARDS_HUT ; 9108: CHK_ROOM
    DB RULE_LIST_END ; 910A: end conditions

; Condition list for inferred matching rule $8E66; pre-command state passed at steps 46. Tests: current room is 55 (RIVER COVE).
COND_IN_RIVER_COVE:
    DB COND_OP_ROOM,ROOM_ID_RIVER_COVE ; 910B: CHK_ROOM
    DB RULE_LIST_END ; 910D: end conditions

; Condition list for inferred matching rule $8E6C; pre-command state passed at steps 47. Tests: current room is 55 (RIVER COVE); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
COND_IN_RIVER_COVE_AND_BOAT_JOURNEY_ACTIVE_SET_AT_910E:
    DB COND_OP_ROOM,ROOM_ID_RIVER_COVE ; 910E: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BOAT_JOURNEY_ACTIVE ; 9110: CHK_FLAG_SET
    DB RULE_LIST_END ; 9112: end conditions

; Condition list for inferred matching rule $8E72; pre-command state passed at steps 48. Tests: current room is 29 (RIVER BANK).
COND_IN_RIVER_BANK:
    DB COND_OP_ROOM,ROOM_ID_RIVER_BANK ; 9113: CHK_ROOM
    DB RULE_LIST_END ; 9115: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 29 (RIVER BANK); variable 3 (BOAT_JOURNEY_ACTIVE) is nonzero.
COND_IN_RIVER_BANK_BOAT_JOURNEY_ACTIVE_SET_AT_9116:
    DB COND_OP_ROOM,ROOM_ID_RIVER_BANK ; 9116: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BOAT_JOURNEY_ACTIVE ; 9118: CHK_FLAG_SET
    DB RULE_LIST_END ; 911A: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 18 (ROCKY GROUND).
COND_IN_ROCKY_GROUND:
    DB COND_OP_ROOM,ROOM_ID_ROCKY_GROUND ; 911B: CHK_ROOM
    DB RULE_LIST_END ; 911D: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 18 (ROCKY GROUND).
COND_IN_ROCKY_GROUND_AT_911E:
    DB COND_OP_ROOM,ROOM_ID_ROCKY_GROUND ; 911E: CHK_ROOM
    DB RULE_LIST_END ; 9120: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero.
COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_ERODED_BANK ; 9121: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_BRANCH_BRIDGE_BUILT ; 9123: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 9125: end conditions

; Condition list for inferred matching rule $8E96; pre-command state passed at steps 56. Tests: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is zero; object 4 (BRANCH) is held or worn.
COND_IN_ERODED_BANK_BRIDGE_BUILT_CLEAR_BRANCH_CARRIED:
    DB COND_OP_ROOM,ROOM_ID_ERODED_BANK ; 9126: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_BRANCH_BRIDGE_BUILT ; 9128: CHK_FLAG_CLEAR
    DB COND_OP_HELD,OBJECT_ID_BRANCH ; 912A: CHK_HELD
    DB RULE_LIST_END ; 912C: end conditions

; Condition list for inferred matching rule $8EA2; pre-command state passed at steps 57. Tests: current room is 5 (ERODED BANK); variable 5 (BRANCH_BRIDGE_BUILT) is nonzero.
COND_IN_ERODED_BANK_AND_BRANCH_BRIDGE_BUILT_SET:
    DB COND_OP_ROOM,ROOM_ID_ERODED_BANK ; 912D: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_BRANCH_BRIDGE_BUILT ; 912F: CHK_FLAG_SET
    DB RULE_LIST_END ; 9131: end conditions

; Condition list for inferred matching rule $8EB4; pre-command state passed at steps 51. Tests: current room is 30 (MOUNTAIN SHELTER).
COND_IN_MOUNTAIN_SHELTER:
    DB COND_OP_ROOM,ROOM_ID_MOUNTAIN_SHELTER ; 9132: CHK_ROOM
    DB RULE_LIST_END ; 9134: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 18 (ROCKY GROUND).
COND_IN_ROCKY_GROUND_AT_9135:
    DB COND_OP_ROOM,ROOM_ID_ROCKY_GROUND ; 9135: CHK_ROOM
    DB RULE_LIST_END ; 9137: end conditions

; Condition list for inferred matching rule $8ECC; pre-command state passed at steps 69. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is zero.
COND_IN_AUTOMATIC_TIPPER_TRUCK_AND_TRUCK_ENGINE_RUNNING_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 9138: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_TRUCK_ENGINE_RUNNING ; 913A: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 913C: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is nonzero.
COND_IN_TRUCK_ENGINE_RUNNING_SET_AT_913D:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 913D: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TRUCK_ENGINE_RUNNING ; 913F: CHK_FLAG_SET
    DB RULE_LIST_END ; 9141: end conditions

; Condition list for inferred matching rule $8ED8; pre-command state passed at steps 64, 66. Tests: current room is 15 (MINING GROUND).
COND_IN_MINING_GROUND:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 9142: CHK_ROOM
    DB RULE_LIST_END ; 9144: end conditions

; Condition list for inferred matching rule $8EDE; pre-command state passed at steps 65. Tests: current room is 15 (MINING GROUND); object 7 (ROPE) is in the room, held or worn.
COND_IN_MINING_GROUND_AND_ROPE_HERE_OR_OWNED:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 9145: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_ROPE ; 9147: CHK_HERE
    DB RULE_LIST_END ; 9149: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 15 (MINING GROUND); object 36 (ROPE ATTACHED TO TRUCK) is in the room, held or worn.
COND_IN_MINING_GROUND_ROPE_ON_TRUCK_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 914A: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK ; 914C: CHK_HERE
    DB RULE_LIST_END ; 914E: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 15 (MINING GROUND); object 7 (ROPE) is in the room, held or worn.
COND_IN_MINING_GROUND_ROPE_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 914F: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_ROPE ; 9151: CHK_HERE
    DB RULE_LIST_END ; 9153: end conditions

; Condition list for inferred matching rule $8EF0; pre-command state passed at steps 67. Tests: current room is 15 (MINING GROUND); object 22 (ROPE ATTACHED TO A ROCK) is in the room, held or worn.
COND_IN_MINING_GROUND_ROPE_ON_ROCK_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 9154: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK ; 9156: CHK_HERE
    DB RULE_LIST_END ; 9158: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is zero.
COND_IN_TRUCK_ENGINE_RUNNING_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 9159: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_TRUCK_ENGINE_RUNNING ; 915B: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 915D: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is nonzero; variable 8 (ROCK_TRUCK_ROPE_CONNECTED) is zero.
COND_IN_TRUCK_ENGINE_RUNNING_SET_ROPE_CONNECTED_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 915E: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TRUCK_ENGINE_RUNNING ; 9160: CHK_FLAG_SET
    DB COND_OP_FLAG_CLEAR,VAR_ID_ROCK_TRUCK_ROPE_CONNECTED ; 9162: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 9164: end conditions

; Condition list for inferred matching rule $8F02; pre-command state passed at steps 70. Tests: current room is 17 (AUTOMATIC TIPPER TRUCK); variable 6 (TRUCK_ENGINE_RUNNING) is nonzero; variable 8 (ROCK_TRUCK_ROPE_CONNECTED) is nonzero.
COND_IN_TRUCK_ENGINE_RUNNING_SET_ROPE_CONNECTED_SET:
    DB COND_OP_ROOM,ROOM_ID_AUTOMATIC_TIPPER_TRUCK ; 9165: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TRUCK_ENGINE_RUNNING ; 9167: CHK_FLAG_SET
    DB COND_OP_FLAG_SET,VAR_ID_ROCK_TRUCK_ROPE_CONNECTED ; 9169: CHK_FLAG_SET
    DB RULE_LIST_END ; 916B: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is zero.
COND_IN_MINING_GROUND_TUNNEL_ROCK_CLEARED_CLEAR:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 916C: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_TUNNEL_ROCK_CLEARED ; 916E: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 9170: end conditions

; Condition list for inferred matching rule $8F14; pre-command state passed at steps 72. Tests: current room is 15 (MINING GROUND); variable 7 (TUNNEL_ROCK_CLEARED) is nonzero.
COND_IN_MINING_GROUND_AND_TUNNEL_ROCK_CLEARED_SET_AT_9171:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 9171: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_TUNNEL_ROCK_CLEARED ; 9173: CHK_FLAG_SET
    DB RULE_LIST_END ; 9175: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 16 (ROCK TUNNEL).
COND_IN_ROCK_TUNNEL:
    DB COND_OP_ROOM,ROOM_ID_ROCK_TUNNEL ; 9176: CHK_ROOM
    DB RULE_LIST_END ; 9178: end conditions

; Condition list for inferred matching rule $8F2C; pre-command state passed at steps 78. Tests: current room is 34 (CONTROL HUT); object 12 (CONTROL SWITCH 12) is in the room, held or worn.
COND_IN_CONTROL_HUT_AND_CONTROL_SWITCH_12_HERE_OR_OWNED:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 9179: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_CONTROL_SWITCH_12 ; 917B: CHK_HERE
    DB RULE_LIST_END ; 917D: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 34 (CONTROL HUT); object 13 (CONTROL SWITCH 13) is in the room, held or worn.
COND_IN_CONTROL_HUT_CONTROL_SWITCH_13_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 917E: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_CONTROL_SWITCH_13 ; 9180: CHK_HERE
    DB RULE_LIST_END ; 9182: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 32 (LANDING CLEARING); object 14 (LANDING LIGHT ON) is in the room, held or worn.
COND_IN_LANDING_AREA_LANDING_LIGHT_ON_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 9183: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ON ; 9185: CHK_HERE
    DB RULE_LIST_END ; 9187: end conditions

; Condition list for inferred matching rule $8F3E; pre-command state passed at steps 80. Tests: current room is 32 (LANDING CLEARING); object 15 (LANDING LIGHT OFF) is in the room, held or worn.
COND_IN_LANDING_CLEARING_AND_LANDING_LIGHT_OFF_HERE_OR_OWNED:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 9188: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_OFF ; 918A: CHK_HERE
    DB RULE_LIST_END ; 918C: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 34 (CONTROL HUT); object 38 (LANDING LIGHT ATTACHMENT 38) is in the room, held or worn.
COND_IN_CONTROL_HUT_LIGHT_ATTACHMENT_38_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 918D: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 ; 918F: CHK_HERE
    DB RULE_LIST_END ; 9191: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 34 (CONTROL HUT); object 39 (LANDING LIGHT ATTACHMENT 39) is in the room, held or worn.
COND_IN_CONTROL_HUT_LIGHT_ATTACHMENT_39_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 9192: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 9194: CHK_HERE
    DB RULE_LIST_END ; 9196: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 32 (LANDING CLEARING); object 9 (PLASTIC EXPLOSIVE) is in the room, held or worn.
COND_IN_LANDING_AREA_EXPLOSIVE_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 9197: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_PLASTIC_EXPLOSIVE ; 9199: CHK_HERE
    DB RULE_LIST_END ; 919B: end conditions

; Condition list for inferred matching rule $8F56; pre-command state passed at steps 81. Tests: current room is 32 (LANDING CLEARING); object 9 (PLASTIC EXPLOSIVE) is in the room, held or worn.
COND_IN_LANDING_AREA_EXPLOSIVE_ACCESSIBLE_AT_919C:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 919C: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_PLASTIC_EXPLOSIVE ; 919E: CHK_HERE
    DB RULE_LIST_END ; 91A0: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 32 (LANDING CLEARING); object 14 (LANDING LIGHT ON) is in the room, held or worn.
COND_IN_LANDING_AREA_LANDING_LIGHT_ON_ACCESSIBLE_AT_91A1:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 91A1: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ON ; 91A3: CHK_HERE
    DB RULE_LIST_END ; 91A5: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 32 (LANDING CLEARING); object 15 (LANDING LIGHT OFF) is in the room, held or worn.
COND_IN_LANDING_AREA_LANDING_LIGHT_OFF_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 91A6: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_OFF ; 91A8: CHK_HERE
    DB RULE_LIST_END ; 91AA: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 32 (LANDING CLEARING); object 38 (LANDING LIGHT ATTACHMENT 38) is in the room, held or worn.
COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_38_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 91AB: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 ; 91AD: CHK_HERE
    DB RULE_LIST_END ; 91AF: end conditions

; Condition list for inferred matching rule $8F7A; pre-command state passed at steps 82. Tests: current room is 32 (LANDING CLEARING); object 39 (LANDING LIGHT ATTACHMENT 39) is in the room, held or worn.
COND_IN_LANDING_AREA_LIGHT_ATTACHMENT_39_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_LANDING_CLEARING ; 91B0: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 91B2: CHK_HERE
    DB RULE_LIST_END ; 91B4: end conditions

; Condition list for inferred matching rule $8F26; pre-command state passed at steps 84. Tests: current room is 34 (CONTROL HUT); variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) is nonzero.
COND_IN_CONTROL_HUT_AND_LANDING_LIGHT_EXPLOSIVE_ARMED_SET:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 91B5: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_LANDING_LIGHT_EXPLOSIVE_ARMED ; 91B7: CHK_FLAG_SET
    DB RULE_LIST_END ; 91B9: end conditions

; Both torch commands test room 38 and object 19 held or worn. Condition list for inferred matching rule $8F80; pre-command state passed at steps 89. Condition list for inferred matching rule $8F86; pre-command state passed at steps 90. Tests: current room is 38 (METAL PLATFORM); object 19 (PEN LIGHT TORCH) is held or worn.
COND_AT_METAL_PLATFORM_WITH_TORCH_CARRIED:
    DB COND_OP_ROOM,ROOM_ID_METAL_PLATFORM ; 91BA: CHK_ROOM
    DB COND_OP_HELD,OBJECT_ID_PEN_LIGHT_TORCH ; 91BC: CHK_HELD
    DB RULE_LIST_END ; 91BE: end conditions

; Room 38 and door object 41 accessible. The door object serves as the exit latch. Condition list for inferred matching rule $8F8C; pre-command state passed at steps 91. Tests: current room is 38 (METAL PLATFORM); object 41 (DOOR TO SOUTH) is in the room, held or worn.
COND_PLATFORM_DOOR_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_METAL_PLATFORM ; 91BF: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_DOOR_TO_SOUTH ; 91C1: CHK_HERE
    DB RULE_LIST_END ; 91C3: end conditions

; Condition list for inferred matching rule $8F9E; pre-command state passed at steps 94. Tests: current room is 41 (SAFE ROOM); variable 12 (SAFE_PROMPT_HANDLED) is zero.
COND_IN_SAFE_ROOM_AND_SAFE_PROMPT_HANDLED_CLEAR_AT_91C4:
    DB COND_OP_ROOM,ROOM_ID_SAFE_ROOM ; 91C4: CHK_ROOM
    DB COND_OP_FLAG_CLEAR,VAR_ID_SAFE_PROMPT_HANDLED ; 91C6: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 91C8: end conditions

; Condition list for inferred matching rule $8FA4; pre-command state passed at steps 95. Tests: current room is 41 (SAFE ROOM); variable 13 (SAFE_COMBINATION_PENDING) is nonzero.
COND_IN_SAFE_ROOM_AND_SAFE_COMBINATION_PENDING_SET:
    DB COND_OP_ROOM,ROOM_ID_SAFE_ROOM ; 91C9: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_SAFE_COMBINATION_PENDING ; 91CB: CHK_FLAG_SET
    DB RULE_LIST_END ; 91CD: end conditions

; Room 41, pending set and event counter zero. A move that leaves room 41 before this check can keep the attempt pending beyond the next command. Tests: current room is 41 (SAFE ROOM); variable 13 (SAFE_COMBINATION_PENDING) is nonzero; variable 4 (TURN_EVENT_COUNTER) is zero.
COND_SAFE_COMBINATION_ATTEMPT_EXPIRED:
    DB COND_OP_ROOM,ROOM_ID_SAFE_ROOM ; 91CE: CHK_ROOM
    DB COND_OP_FLAG_SET,VAR_ID_SAFE_COMBINATION_PENDING ; 91D0: CHK_FLAG_SET
    DB COND_OP_FLAG_CLEAR,VAR_ID_TURN_EVENT_COUNTER ; 91D2: CHK_FLAG_CLEAR
    DB RULE_LIST_END ; 91D4: end conditions

; Condition bytecode referenced by rule table. Tests: object 23 (BRIEFCASE) is held or worn.
COND_BRIEFCASE_CARRIED:
    DB COND_OP_HELD,OBJECT_ID_BRIEFCASE ; 91D5: CHK_HELD
    DB RULE_LIST_END ; 91D7: end conditions

; Condition bytecode referenced by rule table. Tests: object 24 (SECRET PLANS) is in the room, held or worn; object 46 (OPEN BRIEFCASE) is in the room, held or worn.
COND_SECRET_PLANS_ACCESSIBLE_OPEN_BRIEFCASE_ACCESSIBLE:
    DB COND_OP_HERE,OBJECT_ID_SECRET_PLANS ; 91D8: CHK_HERE
    DB COND_OP_HERE,OBJECT_ID_OPEN_BRIEFCASE ; 91DA: CHK_HERE
    DB RULE_LIST_END ; 91DC: end conditions

; Condition bytecode referenced by rule table. Tests: object 24 (SECRET PLANS) is in the room, held or worn.
COND_SECRET_PLANS_ACCESSIBLE:
    DB COND_OP_HERE,OBJECT_ID_SECRET_PLANS ; 91DD: CHK_HERE
    DB RULE_LIST_END ; 91DF: end conditions

; Condition list for inferred matching rule $8FBC; pre-command state passed at steps 98. Tests: current room is 42 (OFFICE); object 20 (GUN) is held or worn; object 26 (COLONEL WORKING) is in the room, held or worn.
COND_IN_OFFICE_GUN_CARRIED_LIVE_COLONEL_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 91E0: CHK_ROOM
    DB COND_OP_HELD,OBJECT_ID_GUN ; 91E2: CHK_HELD
    DB COND_OP_HERE,OBJECT_ID_COLONEL_WORKING ; 91E4: CHK_HERE
    DB RULE_LIST_END ; 91E6: end conditions

; Condition list for inferred matching rule $8FC2; pre-command state passed at steps 99. Tests: current room is 42 (OFFICE); object 29 (CUPBOARD) is in the room, held or worn.
COND_IN_OFFICE_AND_CUPBOARD_HERE_OR_OWNED:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 91E7: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_CUPBOARD ; 91E9: CHK_HERE
    DB RULE_LIST_END ; 91EB: end conditions

; Condition list for inferred matching rule $8FC8; pre-command state passed at steps 100. Condition list for inferred matching rule $8FCE; pre-command state passed at steps 101. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_91EC:
    DB RULE_LIST_END ; 91EC: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 42 (OFFICE).
COND_IN_OFFICE_AT_91ED:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 91ED: CHK_ROOM
    DB RULE_LIST_END ; 91EF: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 48 (AIR ABOVE VOLCANO); object 28 (FLIGHT OPERATOR) is in the room, held or worn.
COND_IN_AIR_ABOVE_VOLCANO_FLIGHT_OPERATOR_ACCESSIBLE:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_VOLCANO ; 91F0: CHK_ROOM
    DB COND_OP_HERE,OBJECT_ID_FLIGHT_OPERATOR ; 91F2: CHK_HERE
    DB RULE_LIST_END ; 91F4: end conditions

; Test the operator-removal flag and helicopter room. Tests: variable 16 (FLIGHT_OPERATOR_REMOVED) is nonzero; current room is 60 (HELICOPTER).
COND_HELICOPTER_OPERATOR_REMOVED:
    DB COND_OP_FLAG_SET,VAR_ID_FLIGHT_OPERATOR_REMOVED ; 91F5: CHK_FLAG_SET
    DB COND_OP_ROOM,ROOM_ID_HELICOPTER ; 91F7: CHK_ROOM
    DB RULE_LIST_END ; 91F9: end conditions

; Test the flag for zero and the helicopter room. The rule does not consult the operator's current object location. Condition list for inferred matching rule $8FE6; pre-command state passed at steps 108. Tests: variable 16 (FLIGHT_OPERATOR_REMOVED) is zero; current room is 60 (HELICOPTER).
COND_HELICOPTER_OPERATOR_FLAG_CLEAR:
    DB COND_OP_FLAG_CLEAR,VAR_ID_FLIGHT_OPERATOR_REMOVED ; 91FA: CHK_FLAG_CLEAR
    DB COND_OP_ROOM,ROOM_ID_HELICOPTER ; 91FC: CHK_ROOM
    DB RULE_LIST_END ; 91FE: end conditions

; Condition list for inferred matching rule $902E; pre-command state passed at steps 107. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_91FF:
    DB RULE_LIST_END ; 91FF: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 48 (AIR ABOVE VOLCANO).
COND_IN_AIR_ABOVE_VOLCANO_AT_9200:
    DB COND_OP_ROOM,ROOM_ID_AIR_ABOVE_VOLCANO ; 9200: CHK_ROOM
    DB RULE_LIST_END ; 9202: end conditions

; Condition bytecode referenced by rule table. Tests: object 3 (MATCH) is held or worn.
COND_MATCH_CARRIED:
    DB COND_OP_HELD,OBJECT_ID_MATCH ; 9203: CHK_HELD
    DB RULE_LIST_END ; 9205: end conditions

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_9206:
    DB RULE_LIST_END ; 9206: end conditions

; ACT_QUIT transfers to the save prompt. The next prompt depends on whether the player chooses to save.
; Actions:
; 1. Enter save/continue/ending interaction; do not continue this list.
; Referenced by rules: $9040.
ACTIONS_OPEN_QUIT_PROMPTS:
    DB ACT_OP_QUIT ; 9207: ACT_QUIT - Enter save/continue/ending interaction; do not continue this list.

; Condition bytecode referenced by rule table. Tests: current room is 24 (AIRCRAFT WRECKAGE).
COND_IN_AIRCRAFT_WRECKAGE:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 9208: CHK_ROOM
    DB RULE_LIST_END ; 920A: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 78: "I'VE HIT MY HEAD ON THE FUSELAGE / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9046.
ACTIONS_SAY_I_VE_HIT_MY_HEAD_ON_THE_FUSELAGE_920B:
    DB ACT_OP_MESSAGE,MSG_ID_HIT_HEAD_ON_FUSELAGE ; 920B: ACT_MESSAGE - Print message 78: "I'VE HIT MY HEAD ON THE FUSELAGE / ".
    DB ACT_OP_AUTO ; 920D: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: object 5 (GUARD) is in the room, held or worn.
COND_GUARD_ACCESSIBLE:
    DB COND_OP_HERE,OBJECT_ID_GUARD ; 920E: CHK_HERE
    DB RULE_LIST_END ; 9210: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 13: "THE GUARD HAS FOLLOWED AND SHOT YOU / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $904C.
ACTIONS_SAY_THE_GUARD_HAS_FOLLOWED_AND_SHOT_YOU_9211:
    DB ACT_OP_MESSAGE,MSG_ID_GUARD_FOLLOWS_AND_SHOOTS ; 9211: ACT_MESSAGE - Print message 13: "THE GUARD HAS FOLLOWED AND SHOT YOU / ".
    DB ACT_OP_END_GAME ; 9213: ACT_END_GAME - End current game at retry flow (used for success and death).

; Condition list for inferred matching rule $9052; pre-command state passed at steps 43. Tests: current room is 25 (GUARDED CLEARING).
COND_IN_GUARDED_CLEARING_AT_9214:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_CLEARING ; 9214: CHK_ROOM
    DB RULE_LIST_END ; 9216: end conditions

; Action list selected by inferred matching rule $9052; observed command steps 43.
; Actions:
; 1. Set current room to room 26 (ROOM_GUARDS_HUT); continue actions without redisplaying yet.
; 2. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $9052.
ACTIONS_9217_SOUTH:
    DB ACT_OP_GOTO,ROOM_ID_GUARDS_HUT ; 9217: ACT_GOTO - Set current room to room 26 (ROOM_GUARDS_HUT); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 9219: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Condition bytecode referenced by rule table. Tests: current room is 0 (AIRCRAFT).
COND_IN_AIRCRAFT_AT_921A:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 921A: CHK_ROOM
    DB RULE_LIST_END ; 921C: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 96: "THE PLANE IS ABOUT TO CRASH / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9058.
ACTIONS_SAY_THE_PLANE_IS_ABOUT_TO_CRASH_921D:
    DB ACT_OP_MESSAGE,MSG_ID_PLANE_ABOUT_TO_CRASH ; 921D: ACT_MESSAGE - Print message 96: "THE PLANE IS ABOUT TO CRASH / ".
    DB ACT_OP_AUTO ; 921F: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 59 (PARACHUTE BUNDLE).
COND_IN_PARACHUTE_BUNDLE_AT_9220:
    DB COND_OP_ROOM,ROOM_ID_PARACHUTE_BUNDLE ; 9220: CHK_ROOM
    DB RULE_LIST_END ; 9222: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 79: "THE PARACHUTE IS SMOTHERING ME / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $905E.
ACTIONS_SAY_THE_PARACHUTE_IS_SMOTHERING_ME_9223:
    DB ACT_OP_MESSAGE,MSG_ID_PARACHUTE_SMOTHERING ; 9223: ACT_MESSAGE - Print message 79: "THE PARACHUTE IS SMOTHERING ME / ".
    DB ACT_OP_AUTO ; 9225: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 24 (AIRCRAFT WRECKAGE).
COND_IN_AIRCRAFT_WRECKAGE_AT_9226:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 9226: CHK_ROOM
    DB RULE_LIST_END ; 9228: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 80: "NO SMOKING / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9064.
ACTIONS_SAY_NO_SMOKING_9229:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_NO_SMOKING ; 9229: ACT_MESSAGE - Print message 80: "NO SMOKING / ".
    DB ACT_OP_AUTO ; 922B: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 25 (GUARDED CLEARING).
COND_IN_GUARDED_CLEARING_AT_922C:
    DB COND_OP_ROOM,ROOM_ID_GUARDED_CLEARING ; 922C: CHK_ROOM
    DB RULE_LIST_END ; 922E: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 81: "DON'T BE A HERO / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $906A.
ACTIONS_SAY_DON_T_BE_A_HERO_922F:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_DONT_BE_A_HERO ; 922F: ACT_MESSAGE - Print message 81: "DON'T BE A HERO / ".
    DB ACT_OP_AUTO ; 9231: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 22 (OPEN CLEARING).
COND_IN_OPEN_CLEARING:
    DB COND_OP_ROOM,ROOM_ID_OPEN_CLEARING ; 9232: CHK_ROOM
    DB RULE_LIST_END ; 9234: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 82: "KEEP ON TRUCKING / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9070.
ACTIONS_SAY_KEEP_ON_TRUCKING_9235:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_KEEP_TRUCKING ; 9235: ACT_MESSAGE - Print message 82: "KEEP ON TRUCKING / ".
    DB ACT_OP_AUTO ; 9237: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 4 (GRASS PLAIN).
COND_IN_GRASS_PLAIN:
    DB COND_OP_ROOM,ROOM_ID_GRASS_PLAIN ; 9238: CHK_ROOM
    DB RULE_LIST_END ; 923A: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 83: "SHE WANTS A PRESENT / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9076.
ACTIONS_SAY_SHE_WANTS_A_PRESENT_923B:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_WOMAN_WANTS_PRESENT ; 923B: ACT_MESSAGE - Print message 83: "SHE WANTS A PRESENT / ".
    DB ACT_OP_AUTO ; 923D: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 29 (RIVER BANK).
COND_IN_RIVER_BANK_AT_923E:
    DB COND_OP_ROOM,ROOM_ID_RIVER_BANK ; 923E: CHK_ROOM
    DB RULE_LIST_END ; 9240: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 84: "THE SEA LOOKS ROUGH / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $907C.
ACTIONS_SAY_THE_SEA_LOOKS_ROUGH_9241:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_ROUGH_SEA ; 9241: ACT_MESSAGE - Print message 84: "THE SEA LOOKS ROUGH / ".
    DB ACT_OP_AUTO ; 9243: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 35 (ROCKY SLOPE 35).
COND_IN_ROCKY_SLOPE_35:
    DB COND_OP_ROOM,ROOM_ID_ROCKY_SLOPE_35 ; 9244: CHK_ROOM
    DB RULE_LIST_END ; 9246: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 85: "BE CAREFULL / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9082.
ACTIONS_SAY_BE_CAREFULL_9247:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_BE_CAREFUL ; 9247: ACT_MESSAGE - Print message 85: "BE CAREFULL / ".
    DB ACT_OP_AUTO ; 9249: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 45 (OPERATING ROOM).
COND_IN_OPERATING_ROOM:
    DB COND_OP_ROOM,ROOM_ID_OPERATING_ROOM ; 924A: CHK_ROOM
    DB RULE_LIST_END ; 924C: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 86: "DON'T SHOOT / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9088.
ACTIONS_SAY_DON_T_SHOOT_924D:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_DONT_SHOOT ; 924D: ACT_MESSAGE - Print message 86: "DON'T SHOOT / ".
    DB ACT_OP_AUTO ; 924F: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 42 (OFFICE).
COND_IN_OFFICE_AT_9250:
    DB COND_OP_ROOM,ROOM_ID_OFFICE ; 9250: CHK_ROOM
    DB RULE_LIST_END ; 9252: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 87: "WASTE HIM / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $908E.
ACTIONS_SAY_WASTE_HIM_9253:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_WASTE_HIM ; 9253: ACT_MESSAGE - Print message 87: "WASTE HIM / ".
    DB ACT_OP_AUTO ; 9255: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_9256:
    DB RULE_LIST_END ; 9256: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 88: "TRY DRAWING A MAP / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $9094.
ACTIONS_SAY_TRY_DRAWING_A_MAP_9257:
    DB ACT_OP_MESSAGE,MSG_ID_HINT_DRAW_A_MAP ; 9257: ACT_MESSAGE - Print message 88: "TRY DRAWING A MAP / ".
    DB ACT_OP_AUTO ; 9259: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 0 (AIRCRAFT).
COND_IN_AIRCRAFT_AT_925A:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT ; 925A: CHK_ROOM
    DB RULE_LIST_END ; 925C: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 89: "I SEE THE GROUND APPROACHING VERY FAST / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $909A, $90A0.
ACTIONS_SAY_I_SEE_THE_GROUND_APPROACHING_VERY_FAST_925D:
    DB ACT_OP_MESSAGE,MSG_ID_GROUND_APPROACHING_FAST ; 925D: ACT_MESSAGE - Print message 89: "I SEE THE GROUND APPROACHING VERY FAST / ".
    DB ACT_OP_AUTO ; 925F: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 58 (MID AIR).
COND_IN_MID_AIR_AT_9260:
    DB COND_OP_ROOM,ROOM_ID_MID_AIR ; 9260: CHK_ROOM
    DB RULE_LIST_END ; 9262: end conditions

; Condition bytecode referenced by rule table. Tests: current room is 24 (AIRCRAFT WRECKAGE).
COND_IN_AIRCRAFT_WRECKAGE_AT_9263:
    DB COND_OP_ROOM,ROOM_ID_AIRCRAFT_WRECKAGE ; 9263: CHK_ROOM
    DB RULE_LIST_END ; 9265: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 90: "IT'S TOO DARK. I CAN'T SEE ANYTHING / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90A6.
ACTIONS_SAY_IT_S_TOO_DARK_I_CAN_T_SEE_ANYTHING_9266:
    DB ACT_OP_MESSAGE,MSG_ID_TOO_DARK_TO_SEE ; 9266: ACT_MESSAGE - Print message 90: "IT'S TOO DARK. I CAN'T SEE ANYTHING / ".
    DB ACT_OP_AUTO ; 9268: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 91: "THERE IS A DARK CORNER WHICH LOOKS / INTERESTING / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90AC.
ACTIONS_SAY_THERE_IS_A_DARK_CORNER_WHICH_LOOKS_9269:
    DB ACT_OP_MESSAGE,MSG_ID_INTERESTING_DARK_CORNER ; 9269: ACT_MESSAGE - Print message 91: "THERE IS A DARK CORNER WHICH LOOKS / INTERESTING / ".
    DB ACT_OP_AUTO ; 926B: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 15 (MINING GROUND).
COND_IN_MINING_GROUND_AT_926C:
    DB COND_OP_ROOM,ROOM_ID_MINING_GROUND ; 926C: CHK_ROOM
    DB RULE_LIST_END ; 926E: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 92: "THERE SEEMS TO BE A MINE SHAFT UNDER / THE ROCK / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90B2.
ACTIONS_SAY_THERE_SEEMS_TO_BE_A_MINE_SHAFT_UNDER_THE_ROCK_926F:
    DB ACT_OP_MESSAGE,MSG_ID_MINE_SHAFT_UNDER_ROCK ; 926F: ACT_MESSAGE - Print message 92: "THERE SEEMS TO BE A MINE SHAFT UNDER / THE ROCK / ".
    DB ACT_OP_AUTO ; 9271: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 16 (ROCK TUNNEL).
COND_IN_ROCK_TUNNEL_AT_9272:
    DB COND_OP_ROOM,ROOM_ID_ROCK_TUNNEL ; 9272: CHK_ROOM
    DB RULE_LIST_END ; 9274: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 93: "THERE IS A VERY SHEER SLOPE GOING DOWN. BE WARNED / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90B8.
ACTIONS_SAY_THERE_IS_A_VERY_SHEER_SLOPE_GOING_DOWN_BE_9275:
    DB ACT_OP_MESSAGE,MSG_ID_WARNING_SHEER_SLOPE ; 9275: ACT_MESSAGE - Print message 93: "THERE IS A VERY SHEER SLOPE GOING DOWN. BE WARNED / ".
    DB ACT_OP_AUTO ; 9277: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Tests: current room is 34 (CONTROL HUT).
COND_IN_CONTROL_HUT:
    DB COND_OP_ROOM,ROOM_ID_CONTROL_HUT ; 9278: CHK_ROOM
    DB RULE_LIST_END ; 927A: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 94: "THERE IS A SIGN ABOVE THE SWITCH SAYING "LANDING LIGHT" / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90BE.
ACTIONS_SAY_THERE_IS_A_SIGN_ABOVE_THE_SWITCH_SAYING_927B:
    DB ACT_OP_MESSAGE,MSG_ID_SIGN_LANDING_LIGHT ; 927B: ACT_MESSAGE - Print message 94: "THERE IS A SIGN ABOVE THE SWITCH SAYING "LANDING LIGHT" / ".
    DB ACT_OP_AUTO ; 927D: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_927E:
    DB RULE_LIST_END ; 927E: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 95: "I SEE NOTHING SPECIAL / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $90C4.
ACTIONS_SAY_I_SEE_NOTHING_SPECIAL_927F:
    DB ACT_OP_MESSAGE,MSG_ID_NOTHING_SPECIAL ; 927F: ACT_MESSAGE - Print message 95: "I SEE NOTHING SPECIAL / ".
    DB ACT_OP_AUTO ; 9281: ACT_AUTO - Finish list and restart automatic rules.

; Condition bytecode referenced by rule table. Always passes: this condition list contains only the $FF terminator.
COND_ALWAYS_AT_9282:
    DB RULE_LIST_END ; 9282: end conditions

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $90CA.
ACTIONS_FINISH_LIST_AND_ENTER_MAIN_TO_REDISPLAY_THE_THEN_9283:
    DB ACT_OP_REDESCRIBE ; 9283: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; GET object 1 then OK; MCP observed held count 1 and location $FE. Action list selected by inferred matching rule $8DC4; observed command steps 1, 18.
; Actions:
; 1. Get object 1 (OBJECT_PACKED_PARACHUTE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8DC4.
ACTIONS_GET_PARACHUTE:
    DB ACT_OP_GET,OBJECT_ID_PACKED_PARACHUTE ; 9284: ACT_GET - Get object 1 (OBJECT_PACKED_PARACHUTE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9286: ACT_OK - Print OK; finish list and restart automatic rules.

; WEAR object 1, SET_FLAG 18, OK; MCP observed held count 0, location $FD and safety flag $FF. Action list selected by inferred matching rule $8DCA; observed command steps 2, 19.
; Actions:
; 1. Wear object 1 (OBJECT_PACKED_PARACHUTE) (inventory checks can end this list early).
; 2. Set variable 18 (PARACHUTE_EXIT_SAFE) to 255 ($FF).
; 3. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8DCA.
ACTIONS_WEAR_PARACHUTE:
    DB ACT_OP_WEAR,OBJECT_ID_PACKED_PARACHUTE ; 9287: ACT_WEAR - Wear object 1 (OBJECT_PACKED_PARACHUTE) (inventory checks can end this list early).
    DB ACT_OP_SET_FLAG,VAR_ID_PARACHUTE_EXIT_SAFE ; 9289: ACT_SET_FLAG - Set variable 18 (PARACHUTE_EXIT_SAFE) to 255 ($FF).
    DB ACT_OP_OK ; 928B: ACT_OK - Print OK; finish list and restart automatic rules.

; Messages 1 and 2 then ACT_END_GAME. Fatal output observed after PULL LEVER from fresh room 0.
; Actions:
; 1. Print message 1: "THE DOOR OPENS,PULLING YOU OUT / WITH A RUSH OF AIR / ".
; 2. Print message 2: "YOU PLUNGE THROUGH THE AIR AND  / LAND,MAKING A LARGE RED MESS.YOU / ARE
; DEAD! / ".
; 3. End current game at retry flow (used for success and death).
; Referenced by rules: $8DD0.
ACTIONS_UNSAFE_AIRCRAFT_EXIT:
    DB ACT_OP_MESSAGE,MSG_ID_AIRCRAFT_DOOR_OPENS ; 928C: ACT_MESSAGE - Print message 1: "THE DOOR OPENS,PULLING YOU OUT / WITH A RUSH OF AIR / ".
    DB ACT_OP_MESSAGE,MSG_ID_FATAL_FALL_WITHOUT_PARACHUTE ; 928E: ACT_MESSAGE - Print message 2: "YOU PLUNGE THROUGH THE AIR AND  / LAND,MAKING A LARGE RED
    ; MESS.YOU / ARE DEAD! / ".
    DB ACT_OP_END_GAME ; 9290: ACT_END_GAME - End current game at retry flow (used for success and death).

; GOTO 58, CLEAR_FLAG 4, REDESCRIBE. At next prompt counter 4 has been incremented to 1. Action list selected by inferred matching rule $8DD6; observed command steps 3, 20.
; Actions:
; 1. Set current room to room 58 (ROOM_MID_AIR); continue actions without redisplaying yet.
; 2. Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
; 3. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8DD6.
ACTIONS_SAFE_AIRCRAFT_EXIT:
    DB ACT_OP_GOTO,ROOM_ID_MID_AIR ; 9291: ACT_GOTO - Set current room to room 58 (ROOM_MID_AIR); continue actions without redisplaying
    ; yet.
    DB ACT_OP_CLEAR_FLAG,VAR_ID_TURN_EVENT_COUNTER ; 9293: ACT_CLEAR_FLAG - Set variable 4 (TURN_EVENT_COUNTER) to 0 ($00).
    DB ACT_OP_REDESCRIBE ; 9295: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Message 10, DESTROY 1, CREATE 33 in current room 58, GOTO 59, REDESCRIBE. MCP observed resulting object locations. Action list selected by inferred matching rule $8DDC; observed command steps 4, 21.
; Actions:
; 1. Print message 10: "THE PARACHUTE OPENS AND YOU / FLOAT DOWN BUT.. / ".
; 2. Make object 1 (OBJECT_PACKED_PARACHUTE) nonexistent ($FC).
; 3. Place object 33 (OBJECT_OPEN_PARACHUTE) in the current room.
; 4. Set current room to room 59 (ROOM_PARACHUTE_BUNDLE); continue actions without redisplaying
; yet.
; 5. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8DDC.
ACTIONS_PULL_PARACHUTE_CORD:
    DB ACT_OP_MESSAGE,MSG_ID_PARACHUTE_OPENS ; 9296: ACT_MESSAGE - Print message 10: "THE PARACHUTE OPENS AND YOU / FLOAT DOWN BUT.. / ".
    DB ACT_OP_DESTROY,OBJECT_ID_PACKED_PARACHUTE ; 9298: ACT_DESTROY - Make object 1 (OBJECT_PACKED_PARACHUTE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_OPEN_PARACHUTE ; 929A: ACT_CREATE - Place object 33 (OBJECT_OPEN_PARACHUTE) in the current room.
    DB ACT_OP_GOTO,ROOM_ID_PARACHUTE_BUNDLE ; 929C: ACT_GOTO - Set current room to room 59 (ROOM_PARACHUTE_BUNDLE); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 929E: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; GOTO room 2 and REDESCRIBE. MCP screen confirms jungle clearing. Action list selected by inferred matching rule $8DE2; observed command steps 5, 22.
; Actions:
; 1. Set current room to room 2 (ROOM_JUNGLE_CLEARING); continue actions without redisplaying yet.
; 2. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8DE2.
ACTIONS_ESCAPE_PARACHUTE_BUNDLE:
    DB ACT_OP_GOTO,ROOM_ID_JUNGLE_CLEARING ; 929F: ACT_GOTO - Set current room to room 2 (ROOM_JUNGLE_CLEARING); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 92A1: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print inventory; finish list and restart automatic rules.
; Referenced by rules: $8DE8.
ACTIONS_PRINT_INVENTORY_FINISH_LIST_AND_RESTART_AUTOMATIC_92A2:
    DB ACT_OP_INVENTORY ; 92A2: ACT_INVENTORY - Print inventory; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 4: "I CAN'T IT'S TOO BIG / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8DEE.
ACTIONS_SAY_I_CAN_T_IT_S_TOO_BIG_92A3:
    DB ACT_OP_MESSAGE,MSG_ID_OBJECT_TOO_BIG ; 92A3: ACT_MESSAGE - Print message 4: "I CAN'T IT'S TOO BIG / ".
    DB ACT_OP_AUTO ; 92A5: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Get object 3 (OBJECT_MATCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8DF4.
ACTIONS_GET_MATCH_92A6:
    DB ACT_OP_GET,OBJECT_ID_MATCH ; 92A6: ACT_GET - Get object 3 (OBJECT_MATCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92A8: ACT_OK - Print OK; finish list and restart automatic rules.

; Try to take loose branch object 4. The finished bridge is object 34. Action list selected by inferred matching rule $8DFA; observed command steps 8, 25.
; Actions:
; 1. Get object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8DFA.
ACTIONS_GET_LOOSE_BRANCH:
    DB ACT_OP_GET,OBJECT_ID_BRANCH ; 92A9: ACT_GET - Get object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92AB: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E00; observed command steps 50.
; Actions:
; 1. Get object 7 (OBJECT_ROPE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E00.
ACTIONS_92AC_GET_ROPE:
    DB ACT_OP_GET,OBJECT_ID_ROPE ; 92AC: ACT_GET - Get object 7 (OBJECT_ROPE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92AE: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E06; observed command steps 73.
; Actions:
; 1. Get object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E06.
ACTIONS_92AF_GET_EXPLOSIVE:
    DB ACT_OP_GET,OBJECT_ID_PLASTIC_EXPLOSIVE ; 92AF: ACT_GET - Get object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92B1: ACT_OK - Print OK; finish list and restart automatic rules.

; Take object 16 if it is in the room, then acknowledge with OK. Action list selected by inferred matching rule $8E0C; observed command steps 11, 28.
; Actions:
; 1. Get object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E0C.
ACTIONS_GET_LUCKY_BEADS:
    DB ACT_OP_GET,OBJECT_ID_LUCKY_BEADS ; 92B2: ACT_GET - Get object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92B4: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E12; observed command steps 42.
; Actions:
; 1. Get object 19 (OBJECT_PEN_LIGHT_TORCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E12.
ACTIONS_92B5_GET_TORCH:
    DB ACT_OP_GET,OBJECT_ID_PEN_LIGHT_TORCH ; 92B5: ACT_GET - Get object 19 (OBJECT_PEN_LIGHT_TORCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92B7: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E18; observed command steps 41.
; Actions:
; 1. Get object 20 (OBJECT_GUN) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E18.
ACTIONS_92B8_GET_GUN:
    DB ACT_OP_GET,OBJECT_ID_GUN ; 92B8: ACT_GET - Get object 20 (OBJECT_GUN) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92BA: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E1E; observed command steps 17, 34.
; Actions:
; 1. Get object 21 (OBJECT_KNIFE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E1E.
ACTIONS_92BB_GET_KNIFE:
    DB ACT_OP_GET,OBJECT_ID_KNIFE ; 92BB: ACT_GET - Get object 21 (OBJECT_KNIFE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92BD: ACT_OK - Print OK; finish list and restart automatic rules.

; Take the closed case object 23 if present. The open case is a separate object and this list never selects it. Action list selected by inferred matching rule $8E24; observed command steps 96.
; Actions:
; 1. Get object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E24.
ACTIONS_GET_CLOSED_BRIEFCASE:
    DB ACT_OP_GET,OBJECT_ID_BRIEFCASE ; 92BE: ACT_GET - Get object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92C0: ACT_OK - Print OK; finish list and restart automatic rules.

; Take the loose plans into held inventory.
; Actions:
; 1. Get object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E2A.
ACTIONS_GET_LOOSE_SECRET_PLANS:
    DB ACT_OP_GET,OBJECT_ID_SECRET_PLANS ; 92C1: ACT_GET - Get object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92C3: ACT_OK - Print OK; finish list and restart automatic rules.

; DROP puts object 16 on the ground before WEAR checks for a held item. The failed WEAR does not revert the drop.
; Actions:
; 1. Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
; 2. Wear object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
; 3. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8E30.
ACTIONS_DROP_THEN_TRY_TO_WEAR_BEADS:
    DB ACT_OP_DROP,OBJECT_ID_LUCKY_BEADS ; 92C4: ACT_DROP - Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
    DB ACT_OP_WEAR,OBJECT_ID_LUCKY_BEADS ; 92C6: ACT_WEAR - Wear object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
    DB ACT_OP_OK ; 92C8: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 5: "THE WHOLE WRECKAGE HAS EXPLODED AND YOU HAVE BEEN BLOWN UP! / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $8E36.
ACTIONS_SAY_THE_WHOLE_WRECKAGE_HAS_EXPLODED_AND_YOU_HAVE_92C9:
    DB ACT_OP_MESSAGE,MSG_ID_AIRCRAFT_WRECKAGE_EXPLODES ; 92C9: ACT_MESSAGE - Print message 5: "THE WHOLE WRECKAGE HAS EXPLODED AND YOU HAVE BEEN BLOWN UP! /
    ; ".
    DB ACT_OP_END_GAME ; 92CB: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print that the string can be felt and prompt again. Action list selected by inferred matching rule $8E3C; observed command steps 9, 26.
; Actions:
; 1. Print message 6: "I CAN FEEL A STRING / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E3C.
ACTIONS_REPORT_HIDDEN_STRING:
    DB ACT_OP_MESSAGE,MSG_ID_FEEL_HIDDEN_STRING ; 92CC: ACT_MESSAGE - Print message 6: "I CAN FEEL A STRING / ".
    DB ACT_OP_AUTO ; 92CE: ACT_AUTO - Finish list and restart automatic rules.

; Print the discovery and place object 16 in the current room. Action list selected by inferred matching rule $8E42; observed command steps 10, 27.
; Actions:
; 1. Print message 7: "SOME LUCKY BEADS FALL OUT / ".
; 2. Place object 16 (OBJECT_LUCKY_BEADS) in the current room.
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8E42.
ACTIONS_REVEAL_BEADS_FROM_STRING:
    DB ACT_OP_MESSAGE,MSG_ID_LUCKY_BEADS_FALL_OUT ; 92CF: ACT_MESSAGE - Print message 7: "SOME LUCKY BEADS FALL OUT / ".
    DB ACT_OP_CREATE,OBJECT_ID_LUCKY_BEADS ; 92D1: ACT_CREATE - Place object 16 (OBJECT_LUCKY_BEADS) in the current room.
    DB ACT_OP_AUTO ; 92D3: ACT_AUTO - Finish list and restart automatic rules.

; Drop and remove the beads, create the knife and remove the woman object. Action list selected by inferred matching rule $8E48; observed command steps 16, 33.
; Actions:
; 1. Print message 8: "SHE TAKES THE BEADS AND DROPS / A KNIFE AT YOUR FEET AND RUNS AWAY / ".
; 2. Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
; 3. Make object 16 (OBJECT_LUCKY_BEADS) nonexistent ($FC).
; 4. Place object 21 (OBJECT_KNIFE) in the current room.
; 5. Make object 8 (OBJECT_NATIVE_WOMAN) nonexistent ($FC).
; 6. Finish list and restart automatic rules.
; Referenced by rules: $8E48.
ACTIONS_EXCHANGE_BEADS_FOR_KNIFE:
    DB ACT_OP_MESSAGE,MSG_ID_WOMAN_TRADES_BEADS_FOR_KNIFE ; 92D4: ACT_MESSAGE - Print message 8: "SHE TAKES THE BEADS AND DROPS / A KNIFE AT YOUR FEET AND RUNS
    ; AWAY / ".
    DB ACT_OP_DROP,OBJECT_ID_LUCKY_BEADS ; 92D6: ACT_DROP - Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_LUCKY_BEADS ; 92D8: ACT_DESTROY - Make object 16 (OBJECT_LUCKY_BEADS) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_KNIFE ; 92DA: ACT_CREATE - Place object 21 (OBJECT_KNIFE) in the current room.
    DB ACT_OP_DESTROY,OBJECT_ID_NATIVE_WOMAN ; 92DC: ACT_DESTROY - Make object 8 (OBJECT_NATIVE_WOMAN) nonexistent ($FC).
    DB ACT_OP_AUTO ; 92DE: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 11: "HER HUSBAND HAS APPEARED AND YOU HAVE A SPEAR THROUGH YOUR HEAD.YOU ARE
; DEAD / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $8E4E.
ACTIONS_SAY_HER_HUSBAND_HAS_APPEARED_AND_YOU_HAVE_A_SPEAR_92DF:
    DB ACT_OP_MESSAGE,MSG_ID_HUSBANDS_SPEAR_ENDING ; 92DF: ACT_MESSAGE - Print message 11: "HER HUSBAND HAS APPEARED AND YOU HAVE A SPEAR THROUGH YOUR
    ; HEAD.YOU ARE DEAD / ".
    DB ACT_OP_END_GAME ; 92E1: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 14: "AT WHAT? / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E54.
ACTIONS_SAY_AT_WHAT_92E2:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_ATTACK_TARGET ; 92E2: ACT_MESSAGE - Print message 14: "AT WHAT? / ".
    DB ACT_OP_AUTO ; 92E4: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E5A; observed command steps 40.
; Actions:
; 1. Print message 15: "THE GUARD FALLS TO HIS KNEES,CLUTCHING / HIS CHEST,AND DIES. A GUN AND
; PENLIGHT / TORCH FALL FROM HIS JACKET / ".
; 2. Make object 5 (OBJECT_GUARD) nonexistent ($FC).
; 3. Place object 43 (OBJECT_DEAD_GUARD) in the current room.
; 4. Place object 19 (OBJECT_PEN_LIGHT_TORCH) in the current room.
; 5. Place object 20 (OBJECT_GUN) in the current room.
; 6. Finish list and restart automatic rules.
; Referenced by rules: $8E5A.
ACTIONS_92E5_KILL_GUARD:
    DB ACT_OP_MESSAGE,MSG_ID_GUARD_DIES_AND_DROPS_EQUIPMENT ; 92E5: ACT_MESSAGE - Print message 15: "THE GUARD FALLS TO HIS KNEES,CLUTCHING / HIS CHEST,AND DIES.
    ; A GUN AND PENLIGHT / TORCH FALL FROM HIS JACKET / ".
    DB ACT_OP_DESTROY,OBJECT_ID_GUARD ; 92E7: ACT_DESTROY - Make object 5 (OBJECT_GUARD) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_DEAD_GUARD_43 ; 92E9: ACT_CREATE - Place object 43 (OBJECT_DEAD_GUARD) in the current room.
    DB ACT_OP_CREATE,OBJECT_ID_PEN_LIGHT_TORCH ; 92EB: ACT_CREATE - Place object 19 (OBJECT_PEN_LIGHT_TORCH) in the current room.
    DB ACT_OP_CREATE,OBJECT_ID_GUN ; 92ED: ACT_CREATE - Place object 20 (OBJECT_GUN) in the current room.
    DB ACT_OP_AUTO ; 92EF: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8E60; observed command steps 44.
; Actions:
; 1. Print message 17: "IT SAYS "RICK WAS 'ERE 27/09" / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E60.
ACTIONS_92F0_READ_GRAFFITI:
    DB ACT_OP_MESSAGE,MSG_ID_GUARDS_HUT_GRAFFITI ; 92F0: ACT_MESSAGE - Print message 17: "IT SAYS "RICK WAS 'ERE 27/09" / ".
    DB ACT_OP_AUTO ; 92F2: ACT_AUTO - Finish list and restart automatic rules.

; Print the boarding response, set the journey flag and run automatic rules. Action list selected by inferred matching rule $8E66; observed command steps 46.
; Actions:
; 1. Print message 18: "YOU ARE IN THE BOAT / ".
; 2. Set variable 3 (BOAT_JOURNEY_ACTIVE) to 255 ($FF).
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8E66.
ACTIONS_START_BOAT_JOURNEY:
    DB ACT_OP_MESSAGE,MSG_ID_PLAYER_IN_BOAT ; 92F3: ACT_MESSAGE - Print message 18: "YOU ARE IN THE BOAT / ".
    DB ACT_OP_SET_FLAG,VAR_ID_BOAT_JOURNEY_ACTIVE ; 92F5: ACT_SET_FLAG - Set variable 3 (BOAT_JOURNEY_ACTIVE) to 255 ($FF).
    DB ACT_OP_AUTO ; 92F7: ACT_AUTO - Finish list and restart automatic rules.

; Move to room 29 and keep the journey flag set for the get-out question. Action list selected by inferred matching rule $8E6C; observed command steps 47.
; Actions:
; 1. Set current room to room 29 (ROOM_RIVER_BANK); continue actions without redisplaying yet.
; 2. Print message 20: "YOU FLOAT DOWNSTREAM AND / DRIFT TO A HALT / ".
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8E6C.
ACTIONS_FLOAT_TO_RIVER_BANK:
    DB ACT_OP_GOTO,ROOM_ID_RIVER_BANK ; 92F8: ACT_GOTO - Set current room to room 29 (ROOM_RIVER_BANK); continue actions without
    ; redisplaying yet.
    DB ACT_OP_MESSAGE,MSG_ID_BOAT_DRIFTS_TO_HALT ; 92FA: ACT_MESSAGE - Print message 20: "YOU FLOAT DOWNSTREAM AND / DRIFT TO A HALT / ".
    DB ACT_OP_AUTO ; 92FC: ACT_AUTO - Finish list and restart automatic rules.

; Print the empty boat drifting away, remove object 6 and clear the journey flag. Action list selected by inferred matching rule $8E72; observed command steps 48.
; Actions:
; 1. Print message 22: "THE BOAT FLOATS DOWNSTREAM / ".
; 2. Make object 6 (OBJECT_BOAT) nonexistent ($FC).
; 3. Set variable 3 (BOAT_JOURNEY_ACTIVE) to 0 ($00).
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8E72.
ACTIONS_LEAVE_BOAT_AND_CLEAR_JOURNEY:
    DB ACT_OP_MESSAGE,MSG_ID_EMPTY_BOAT_FLOATS_DOWNSTREAM ; 92FD: ACT_MESSAGE - Print message 22: "THE BOAT FLOATS DOWNSTREAM / ".
    DB ACT_OP_DESTROY,OBJECT_ID_BOAT ; 92FF: ACT_DESTROY - Make object 6 (OBJECT_BOAT) nonexistent ($FC).
    DB ACT_OP_CLEAR_FLAG,VAR_ID_BOAT_JOURNEY_ACTIVE ; 9301: ACT_CLEAR_FLAG - Set variable 3 (BOAT_JOURNEY_ACTIVE) to 0 ($00).
    DB ACT_OP_AUTO ; 9303: ACT_AUTO - Finish list and restart automatic rules.

; Print the downstream patrol ending. Used by the command rule for NO at the bank.
; Actions:
; 1. Print message 23: "YOU FLOAT DOWNSTREAM INTO THE SEA WHERE A PATROLLING HELICOPTER SHOOTS YOU
; / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $8E78.
ACTIONS_BOAT_DRIFT_ENDING_AFTER_NO:
    DB ACT_OP_MESSAGE,MSG_ID_DOWNSTREAM_HELICOPTER_ENDING ; 9304: ACT_MESSAGE - Print message 23: "YOU FLOAT DOWNSTREAM INTO THE SEA WHERE A PATROLLING
    ; HELICOPTER SHOOTS YOU / ".
    DB ACT_OP_END_GAME ; 9306: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 25: "THE LEDGE IS TOO HIGH / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E7E.
ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_9307:
    DB ACT_OP_MESSAGE,MSG_ID_LEDGE_TOO_HIGH ; 9307: ACT_MESSAGE - Print message 25: "THE LEDGE IS TOO HIGH / ".
    DB ACT_OP_AUTO ; 9309: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 25: "THE LEDGE IS TOO HIGH / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E84.
ACTIONS_SAY_THE_LEDGE_IS_TOO_HIGH_930A:
    DB ACT_OP_MESSAGE,MSG_ID_LEDGE_TOO_HIGH ; 930A: ACT_MESSAGE - Print message 25: "THE LEDGE IS TOO HIGH / ".
    DB ACT_OP_AUTO ; 930C: ACT_AUTO - Finish list and restart automatic rules.

; Report that attempting the south crossing would be fatal and resume automatic rules.
; Actions:
; 1. Print message 26: "I'LL KILL MYSELF IF I TRY / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8E8A, $8E90.
ACTIONS_REFUSE_ERODED_BANK_CROSSING:
    DB ACT_OP_MESSAGE,MSG_ID_ERODED_BANK_UNSAFE_CROSSING ; 930D: ACT_MESSAGE - Print message 26: "I'LL KILL MYSELF IF I TRY / ".
    DB ACT_OP_AUTO ; 930F: ACT_AUTO - Finish list and restart automatic rules.

; Drop and remove the loose branch, create the bridge object and latch the south crossing. Action list selected by inferred matching rule $8E96; observed command steps 56.
; Actions:
; 1. Print message 28: "THE STICK FORMS A BRIDGE ACROSS / THE CREVASSE / ".
; 2. Drop object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
; 3. Make object 4 (OBJECT_BRANCH) nonexistent ($FC).
; 4. Place object 34 (OBJECT_STICK_MAKING_A_BRIDGE) in the current room.
; 5. Set variable 5 (BRANCH_BRIDGE_BUILT) to 255 ($FF).
; 6. Finish list and restart automatic rules.
; Referenced by rules: $8E96, $8E9C.
ACTIONS_BUILD_BRANCH_BRIDGE:
    DB ACT_OP_MESSAGE,MSG_ID_BRANCH_FORMS_BRIDGE ; 9310: ACT_MESSAGE - Print message 28: "THE STICK FORMS A BRIDGE ACROSS / THE CREVASSE / ".
    DB ACT_OP_DROP,OBJECT_ID_BRANCH ; 9312: ACT_DROP - Drop object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_BRANCH ; 9314: ACT_DESTROY - Make object 4 (OBJECT_BRANCH) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_STICK_MAKING_A_BRIDGE ; 9316: ACT_CREATE - Place object 34 (OBJECT_STICK_MAKING_A_BRIDGE) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_BRANCH_BRIDGE_BUILT ; 9318: ACT_SET_FLAG - Set variable 5 (BRANCH_BRIDGE_BUILT) to 255 ($FF).
    DB ACT_OP_AUTO ; 931A: ACT_AUTO - Finish list and restart automatic rules.

; Print the crossing response and move to rocky slope room 6. Action list selected by inferred matching rule $8EA2; observed command steps 57.
; Actions:
; 1. Print message 29: "THE BRANCH IS WOBBLY BUT SAFE / ".
; 2. Set current room to room 6 (ROOM_ROCKY_SLOPE); continue actions without redisplaying yet.
; 3. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8EA2, $8EA8.
ACTIONS_CROSS_BRANCH_BRIDGE_SOUTH:
    DB ACT_OP_MESSAGE,MSG_ID_BRIDGE_WOBBLY_BUT_SAFE ; 931B: ACT_MESSAGE - Print message 29: "THE BRANCH IS WOBBLY BUT SAFE / ".
    DB ACT_OP_GOTO,ROOM_ID_ROCKY_SLOPE ; 931D: ACT_GOTO - Set current room to room 6 (ROOM_ROCKY_SLOPE); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 931F: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Unused by the ordinary GET BRANCH path because its command row is shadowed.
; Actions:
; 1. Print message 27: "I CAN'T. IT'S STUCK IN THE MUD / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8EAE.
ACTIONS_REPORT_BRIDGE_STUCK_IN_MUD:
    DB ACT_OP_MESSAGE,MSG_ID_BRANCH_STUCK_IN_MUD ; 9320: ACT_MESSAGE - Print message 27: "I CAN'T. IT'S STUCK IN THE MUD / ".
    DB ACT_OP_AUTO ; 9322: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8EB4; observed command steps 51.
; Actions:
; 1. Print message 30: "I TUMBLE DOWN THE ROCK FACE,BUT / LAND SAFELY AT THE BOTTOM / ".
; 2. Set current room to room 18 (ROOM_ROCKY_GROUND); continue actions without redisplaying yet.
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8EB4, $8EBA.
ACTIONS_9323_DOWN:
    DB ACT_OP_MESSAGE,MSG_ID_SAFE_TUMBLE_DOWN_ROCK_FACE ; 9323: ACT_MESSAGE - Print message 30: "I TUMBLE DOWN THE ROCK FACE,BUT / LAND SAFELY AT THE BOTTOM /
    ; ".
    DB ACT_OP_GOTO,ROOM_ID_ROCKY_GROUND ; 9325: ACT_GOTO - Set current room to room 18 (ROOM_ROCKY_GROUND); continue actions without
    ; redisplaying yet.
    DB ACT_OP_AUTO ; 9327: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 31: "I CANT DO IT.THE ROCK IS TOO STEEP / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8EC0, $8EC6.
ACTIONS_SAY_I_CANT_DO_IT_THE_ROCK_IS_TOO_STEEP_9328:
    DB ACT_OP_MESSAGE,MSG_ID_ROCK_TOO_STEEP ; 9328: ACT_MESSAGE - Print message 31: "I CANT DO IT.THE ROCK IS TOO STEEP / ".
    DB ACT_OP_AUTO ; 932A: ACT_AUTO - Finish list and restart automatic rules.

; Print engine start, set the engine flag and enter automatic rules. Action list selected by inferred matching rule $8ECC; observed command steps 69.
; Actions:
; 1. Print message 32: "THE ENGINE TURNS AND BURST INTO LIFE / ".
; 2. Set variable 6 (TRUCK_ENGINE_RUNNING) to 255 ($FF).
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8ECC.
ACTIONS_START_TRUCK_ENGINE:
    DB ACT_OP_MESSAGE,MSG_ID_TRUCK_ENGINE_STARTS ; 932B: ACT_MESSAGE - Print message 32: "THE ENGINE TURNS AND BURST INTO LIFE / ".
    DB ACT_OP_SET_FLAG,VAR_ID_TRUCK_ENGINE_RUNNING ; 932D: ACT_SET_FLAG - Set variable 6 (TRUCK_ENGINE_RUNNING) to 255 ($FF).
    DB ACT_OP_AUTO ; 932F: ACT_AUTO - Finish list and restart automatic rules.

; Print engine stop, clear the engine flag and enter automatic rules.
; Actions:
; 1. Print message 33: "THE ENGINE WHINES AND STOPS / ".
; 2. Set variable 6 (TRUCK_ENGINE_RUNNING) to 0 ($00).
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8ED2.
ACTIONS_STOP_TRUCK_ENGINE:
    DB ACT_OP_MESSAGE,MSG_ID_TRUCK_ENGINE_STOPS ; 9330: ACT_MESSAGE - Print message 33: "THE ENGINE WHINES AND STOPS / ".
    DB ACT_OP_CLEAR_FLAG,VAR_ID_TRUCK_ENGINE_RUNNING ; 9332: ACT_CLEAR_FLAG - Set variable 6 (TRUCK_ENGINE_RUNNING) to 0 ($00).
    DB ACT_OP_AUTO ; 9334: ACT_AUTO - Finish list and restart automatic rules.

; Print the target question and resume automatic processing. Action list selected by inferred matching rule $8ED8; observed command steps 64, 66.
; Actions:
; 1. Print message 36: "WHAT TO? / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8ED8.
ACTIONS_ASK_ROPE_ATTACHMENT_TARGET:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_ROPE_ATTACHMENT_TARGET ; 9335: ACT_MESSAGE - Print message 36: "WHAT TO? / ".
    DB ACT_OP_AUTO ; 9337: ACT_AUTO - Finish list and restart automatic rules.

; Replace object 36 with the joined rope, remove the visible rock object and set the connection latch.
; Actions:
; 1. Make object 35 (OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP) nonexistent ($FC).
; 2. Make object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) nonexistent ($FC).
; 3. Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
; 4. Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
; 5. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8EE4.
ACTIONS_JOIN_TRUCK_ROPE_TO_ROCK:
    DB ACT_OP_DESTROY,OBJECT_ID_LARGE_ROCK_WITH_AN_INSET_GRIP ; 9338: ACT_DESTROY - Make object 35 (OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP) nonexistent ($FC).
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK ; 933A: ACT_DESTROY - Make object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK_AND_ROCK ; 933C: ACT_CREATE - Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_ROCK_TRUCK_ROPE_CONNECTED ; 933E: ACT_SET_FLAG - Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
    DB ACT_OP_OK ; 9340: ACT_OK - Print OK; finish list and restart automatic rules.

; Remove the visible rock object before DROP. If the rope is on the ground, DROP aborts the list after that first state change. Action list selected by inferred matching rule $8EDE; observed command steps 65.
; Actions:
; 1. Make object 35 (OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP) nonexistent ($FC).
; 2. Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
; 3. Make object 7 (OBJECT_ROPE) nonexistent ($FC).
; 4. Place object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) in the current room.
; 5. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8EDE.
ACTIONS_TIE_LOOSE_ROPE_TO_ROCK:
    DB ACT_OP_DESTROY,OBJECT_ID_LARGE_ROCK_WITH_AN_INSET_GRIP ; 9341: ACT_DESTROY - Make object 35 (OBJECT_LARGE_ROCK_WITH_AN_INSET_GRIP) nonexistent ($FC).
    DB ACT_OP_DROP,OBJECT_ID_ROPE ; 9343: ACT_DROP - Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE ; 9345: ACT_DESTROY - Make object 7 (OBJECT_ROPE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK ; 9347: ACT_CREATE - Place object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) in the current room.
    DB ACT_OP_OK ; 9349: ACT_OK - Print OK; finish list and restart automatic rules.

; Drop and remove the loose rope, then create single attachment object 36.
; Actions:
; 1. Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
; 2. Make object 7 (OBJECT_ROPE) nonexistent ($FC).
; 3. Place object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) in the current room.
; 4. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8EEA.
ACTIONS_TIE_LOOSE_ROPE_TO_TRUCK:
    DB ACT_OP_DROP,OBJECT_ID_ROPE ; 934A: ACT_DROP - Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE ; 934C: ACT_DESTROY - Make object 7 (OBJECT_ROPE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK ; 934E: ACT_CREATE - Place object 36 (OBJECT_ROPE_ATTACHED_TO_TRUCK) in the current room.
    DB ACT_OP_OK ; 9350: ACT_OK - Print OK; finish list and restart automatic rules.

; Replace object 22 with the joined rope and set the connection latch. Action list selected by inferred matching rule $8EF0; observed command steps 67.
; Actions:
; 1. Make object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) nonexistent ($FC).
; 2. Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
; 3. Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
; 4. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8EF0.
ACTIONS_JOIN_ROCK_ROPE_TO_TRUCK:
    DB ACT_OP_DESTROY,OBJECT_ID_ROPE_ATTACHED_TO_A_ROCK ; 9351: ACT_DESTROY - Make object 22 (OBJECT_ROPE_ATTACHED_TO_A_ROCK) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_ROPE_ATTACHED_TO_TRUCK_AND_ROCK ; 9353: ACT_CREATE - Place object 37 (OBJECT_ROPE_ATTACHED_TO_TRUCK_AND_ROCK) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_ROCK_TRUCK_ROPE_CONNECTED ; 9355: ACT_SET_FLAG - Set variable 8 (ROCK_TRUCK_ROPE_CONNECTED) to 255 ($FF).
    DB ACT_OP_OK ; 9357: ACT_OK - Print OK; finish list and restart automatic rules.

; Print the pedal movement and return to automatic rules.
; Actions:
; 1. Print message 37: "THE PEDAL SINKS DOWN / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8EF6.
ACTIONS_REPORT_UNPOWERED_PEDAL:
    DB ACT_OP_MESSAGE,MSG_ID_UNPOWERED_PEDAL_MOVES ; 9358: ACT_MESSAGE - Print message 37: "THE PEDAL SINKS DOWN / ".
    DB ACT_OP_AUTO ; 935A: ACT_AUTO - Finish list and restart automatic rules.

; Print truck movement and stop, leaving the rock state unchanged.
; Actions:
; 1. Print message 38: "THE TRUCK MOVES FORWARD,THEN STOPS / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8EFC.
ACTIONS_REPORT_TRUCK_MOVEMENT_WITHOUT_ROPE:
    DB ACT_OP_MESSAGE,MSG_ID_TRUCK_MOVES_WITHOUT_ROPE ; 935B: ACT_MESSAGE - Print message 38: "THE TRUCK MOVES FORWARD,THEN STOPS / ".
    DB ACT_OP_AUTO ; 935D: ACT_AUTO - Finish list and restart automatic rules.

; Report the rock movement and set TUNNEL_ROCK_CLEARED. Action list selected by inferred matching rule $8F02; observed command steps 70.
; Actions:
; 1. Print message 39: "THE TRUCK MOVES FORWARDS WITH / A JOLT,PULLING THE ROCK AWAY / ".
; 2. Set variable 7 (TUNNEL_ROCK_CLEARED) to 255 ($FF).
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8F02.
ACTIONS_PULL_TRUCK_TUNNEL_ROCK_AWAY:
    DB ACT_OP_MESSAGE,MSG_ID_TRUCK_PULLS_ROCK_AWAY ; 935E: ACT_MESSAGE - Print message 39: "THE TRUCK MOVES FORWARDS WITH / A JOLT,PULLING THE ROCK AWAY
    ; / ".
    DB ACT_OP_SET_FLAG,VAR_ID_TUNNEL_ROCK_CLEARED ; 9360: ACT_SET_FLAG - Set variable 7 (TUNNEL_ROCK_CLEARED) to 255 ($FF).
    DB ACT_OP_AUTO ; 9362: ACT_AUTO - Finish list and restart automatic rules.

; Trailing $FF after ACT_AUTO at $9362. That terminal action leaves the list before this byte.
UNREAD_TRUCK_ACTION_TERMINATOR:
    DB $FF ; 9363: trailing terminator after ACT_AUTO

; Print the blocked south response and resume automatic rules.
; Actions:
; 1. Print message 41: "I HAVE JUST WALKED INTO THE ROCK / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8F08, $8F0E.
ACTIONS_REPORT_TUNNEL_ROCK_BLOCKAGE:
    DB ACT_OP_MESSAGE,MSG_ID_WALKED_INTO_TUNNEL_ROCK ; 9364: ACT_MESSAGE - Print message 41: "I HAVE JUST WALKED INTO THE ROCK / ".
    DB ACT_OP_AUTO ; 9366: ACT_AUTO - Finish list and restart automatic rules.

; Print the passage description, move to room 16 and redisplay. Action list selected by inferred matching rule $8F14; observed command steps 72.
; Actions:
; 1. Print message 42: "THE PASSAGE IS DARK AND DAMP / ".
; 2. Set current room to room 16 (ROOM_ROCK_TUNNEL); continue actions without redisplaying yet.
; 3. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8F14, $8F1A.
ACTIONS_ENTER_CLEARED_ROCK_TUNNEL:
    DB ACT_OP_MESSAGE,MSG_ID_TUNNEL_DARK_AND_DAMP ; 9367: ACT_MESSAGE - Print message 42: "THE PASSAGE IS DARK AND DAMP / ".
    DB ACT_OP_GOTO,ROOM_ID_ROCK_TUNNEL ; 9369: ACT_GOTO - Set current room to room 16 (ROOM_ROCK_TUNNEL); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 936B: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 43: "IT SAYS "DANGER BELOW" / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8F20.
ACTIONS_SAY_IT_SAYS_DANGER_BELOW_936C:
    DB ACT_OP_MESSAGE,MSG_ID_SIGN_DANGER_BELOW ; 936C: ACT_MESSAGE - Print message 43: "IT SAYS "DANGER BELOW" / ".
    DB ACT_OP_AUTO ; 936E: ACT_AUTO - Finish list and restart automatic rules.

; Swap objects 12 and 13, then 14 and 15. Socket objects 38 and 39 are outside both swaps. Action list selected by inferred matching rule $8F2C; observed command steps 78.
; Actions:
; 1. Print message 44: "THE SWITCH CLICKS ACROSS / ".
; 2. Swap locations of object 12 (OBJECT_CONTROL_SWITCH) and object 13 (OBJECT_CONTROL_SWITCH).
; 3. Swap locations of object 14 (OBJECT_LANDING_LIGHT_ON) and object 15
; (OBJECT_LANDING_LIGHT_OFF).
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8F2C, $8F32.
ACTIONS_SWAP_SWITCH_AND_INTACT_BULB_STATES:
    DB ACT_OP_MESSAGE,MSG_ID_CONTROL_SWITCH_CLICKS ; 936F: ACT_MESSAGE - Print message 44: "THE SWITCH CLICKS ACROSS / ".
    DB ACT_OP_SWAP,OBJECT_ID_CONTROL_SWITCH_12 ; 9371: ACT_SWAP - Swap locations of object 12 (OBJECT_CONTROL_SWITCH) and object 13
    ; (OBJECT_CONTROL_SWITCH).
    DB ACT_OP_SWAP,OBJECT_ID_LANDING_LIGHT_ON ; 9373: ACT_SWAP - Swap locations of object 14 (OBJECT_LANDING_LIGHT_ON) and object 15
    ; (OBJECT_LANDING_LIGHT_OFF).
    DB ACT_OP_AUTO ; 9375: ACT_AUTO - Finish list and restart automatic rules.

; Remove the lit bulb and install bare socket state 38.
; Actions:
; 1. Print message 45: "THE BULB POPS OUT AND SMASHES ON / THE ROCKY GROUND / ".
; 2. Make object 14 (OBJECT_LANDING_LIGHT_ON) nonexistent ($FC).
; 3. Place object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8F38.
ACTIONS_REPLACE_LIT_BULB_WITH_LIVE_SOCKET:
    DB ACT_OP_MESSAGE,MSG_ID_LANDING_BULB_BREAKS ; 9376: ACT_MESSAGE - Print message 45: "THE BULB POPS OUT AND SMASHES ON / THE ROCKY GROUND / ".
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_ON ; 9378: ACT_DESTROY - Make object 14 (OBJECT_LANDING_LIGHT_ON) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 ; 937A: ACT_CREATE - Place object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
    DB ACT_OP_AUTO ; 937C: ACT_AUTO - Finish list and restart automatic rules.

; Remove the unlit bulb and install bare socket state 39. Action list selected by inferred matching rule $8F3E; observed command steps 80.
; Actions:
; 1. Print message 45: "THE BULB POPS OUT AND SMASHES ON / THE ROCKY GROUND / ".
; 2. Make object 15 (OBJECT_LANDING_LIGHT_OFF) nonexistent ($FC).
; 3. Place object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8F3E.
ACTIONS_REPLACE_UNLIT_BULB_WITH_UNPOWERED_SOCKET:
    DB ACT_OP_MESSAGE,MSG_ID_LANDING_BULB_BREAKS ; 937D: ACT_MESSAGE - Print message 45: "THE BULB POPS OUT AND SMASHES ON / THE ROCKY GROUND / ".
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_OFF ; 937F: ACT_DESTROY - Make object 15 (OBJECT_LANDING_LIGHT_OFF) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 9381: ACT_CREATE - Place object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
    DB ACT_OP_AUTO ; 9383: ACT_AUTO - Finish list and restart automatic rules.

; Change socket 38 to 39 and switch 12 to 13. The condition needs the socket accessible from the hut.
; Actions:
; 1. Print message 44: "THE SWITCH CLICKS ACROSS / ".
; 2. Make object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
; 3. Place object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
; 4. Make object 12 (OBJECT_CONTROL_SWITCH) nonexistent ($FC).
; 5. Place object 13 (OBJECT_CONTROL_SWITCH) in the current room.
; 6. Finish list and restart automatic rules.
; Referenced by rules: $8F44.
ACTIONS_REPLACE_LIVE_SOCKET_WITH_UNPOWERED_SOCKET:
    DB ACT_OP_MESSAGE,MSG_ID_CONTROL_SWITCH_CLICKS ; 9384: ACT_MESSAGE - Print message 44: "THE SWITCH CLICKS ACROSS / ".
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 ; 9386: ACT_DESTROY - Make object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 9388: ACT_CREATE - Place object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
    DB ACT_OP_DESTROY,OBJECT_ID_CONTROL_SWITCH_12 ; 938A: ACT_DESTROY - Make object 12 (OBJECT_CONTROL_SWITCH) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_CONTROL_SWITCH_13 ; 938C: ACT_CREATE - Place object 13 (OBJECT_CONTROL_SWITCH) in the current room.
    DB ACT_OP_AUTO ; 938E: ACT_AUTO - Finish list and restart automatic rules.

; Reverse the socket and switch replacements when the later row passes.
; Actions:
; 1. Print message 44: "THE SWITCH CLICKS ACROSS / ".
; 2. Make object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
; 3. Place object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
; 4. Make object 13 (OBJECT_CONTROL_SWITCH) nonexistent ($FC).
; 5. Place object 12 (OBJECT_CONTROL_SWITCH) in the current room.
; 6. Finish list and restart automatic rules.
; Referenced by rules: $8F4A.
ACTIONS_REPLACE_UNPOWERED_SOCKET_WITH_LIVE_SOCKET:
    DB ACT_OP_MESSAGE,MSG_ID_CONTROL_SWITCH_CLICKS ; 938F: ACT_MESSAGE - Print message 44: "THE SWITCH CLICKS ACROSS / ".
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 9391: ACT_DESTROY - Make object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_38 ; 9393: ACT_CREATE - Place object 38 (OBJECT_LANDING_LIGHT_ATTACHMENT) in the current room.
    DB ACT_OP_DESTROY,OBJECT_ID_CONTROL_SWITCH_13 ; 9395: ACT_DESTROY - Make object 13 (OBJECT_CONTROL_SWITCH) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_CONTROL_SWITCH_12 ; 9397: ACT_CREATE - Place object 12 (OBJECT_CONTROL_SWITCH) in the current room.
    DB ACT_OP_AUTO ; 9399: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8F56; observed command steps 81.
; Actions:
; 1. Print message 46: "INTO WHAT? / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8F50, $8F56.
ACTIONS_939A_INSERT_EXPLOSIVE:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_TARGET_CONTAINER ; 939A: ACT_MESSAGE - Print message 46: "INTO WHAT? / ".
    DB ACT_OP_AUTO ; 939C: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 47: "I CAN'T, THE BULB IS IN THE WAY / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8F5C, $8F62.
ACTIONS_SAY_I_CAN_T_THE_BULB_IS_IN_THE_WAY_939D:
    DB ACT_OP_MESSAGE,MSG_ID_LANDING_BULB_IN_WAY ; 939D: ACT_MESSAGE - Print message 47: "I CAN'T, THE BULB IS IN THE WAY / ".
    DB ACT_OP_AUTO ; 939F: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 48: "THERE IS AN ENORMOUS EXPLOSION AS THE / DYNAMITE EXPLODES. YOU ARE DEAD /
; ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $8F68, $8F6E.
ACTIONS_SAY_THERE_IS_AN_ENORMOUS_EXPLOSION_AS_THE_93A0:
    DB ACT_OP_MESSAGE,MSG_ID_LANDING_LIGHT_EXPLOSION_ENDING ; 93A0: ACT_MESSAGE - Print message 48: "THERE IS AN ENORMOUS EXPLOSION AS THE / DYNAMITE EXPLODES.
    ; YOU ARE DEAD / ".
    DB ACT_OP_END_GAME ; 93A2: ACT_END_GAME - End current game at retry flow (used for success and death).

; Action list selected by inferred matching rule $8F7A; observed command steps 82.
; Actions:
; 1. Drop object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list early).
; 2. Make object 9 (OBJECT_PLASTIC_EXPLOSIVE) nonexistent ($FC).
; 3. Make object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
; 4. Place object 40 (OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT) in the current room.
; 5. Set variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) to 255 ($FF).
; 6. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8F74, $8F7A.
ACTIONS_93A3_INTO_LIGHT:
    DB ACT_OP_DROP,OBJECT_ID_PLASTIC_EXPLOSIVE ; 93A3: ACT_DROP - Drop object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list
    ; early).
    DB ACT_OP_DESTROY,OBJECT_ID_PLASTIC_EXPLOSIVE ; 93A5: ACT_DESTROY - Make object 9 (OBJECT_PLASTIC_EXPLOSIVE) nonexistent ($FC).
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_ATTACHMENT_39 ; 93A7: ACT_DESTROY - Make object 39 (OBJECT_LANDING_LIGHT_ATTACHMENT) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_LANDING_LIGHT_WITH_DYNAMITE_IN_IT ; 93A9: ACT_CREATE - Place object 40 (OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_LANDING_LIGHT_EXPLOSIVE_ARMED ; 93AB: ACT_SET_FLAG - Set variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) to 255 ($FF).
    DB ACT_OP_OK ; 93AD: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8F26; observed command steps 84.
; Actions:
; 1. Set variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) to 0 ($00).
; 2. Print message 49: "THERE IS A BIG EXPLOSION AND YOU HEAR / THE SOUND OF A TANK MOVING / ".
; 3. Set variable 10 (TANK_DIVERTED_TO_LANDING) to 255 ($FF).
; 4. Make object 40 (OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT) nonexistent ($FC).
; 5. Make object 17 (OBJECT_TANK) nonexistent ($FC).
; 6. Set current room to room 32 (ROOM_LANDING_CLEARING); continue actions without redisplaying
; yet.
; 7. Place object 17 (OBJECT_TANK) in the current room.
; 8. Set current room to room 34 (ROOM_CONTROL_HUT); continue actions without redisplaying yet.
; 9. Finish list and restart automatic rules.
; Referenced by rules: $8F26.
ACTIONS_93AE_SWITCH_SWITCH:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_LANDING_LIGHT_EXPLOSIVE_ARMED ; 93AE: ACT_CLEAR_FLAG - Set variable 9 (LANDING_LIGHT_EXPLOSIVE_ARMED) to 0 ($00).
    DB ACT_OP_MESSAGE,MSG_ID_TANK_DIVERTED_BY_EXPLOSION ; 93B0: ACT_MESSAGE - Print message 49: "THERE IS A BIG EXPLOSION AND YOU HEAR / THE SOUND OF A TANK
    ; MOVING / ".
    DB ACT_OP_SET_FLAG,VAR_ID_TANK_DIVERTED_TO_LANDING ; 93B2: ACT_SET_FLAG - Set variable 10 (TANK_DIVERTED_TO_LANDING) to 255 ($FF).
    DB ACT_OP_DESTROY,OBJECT_ID_LANDING_LIGHT_WITH_DYNAMITE_IN_IT ; 93B4: ACT_DESTROY - Make object 40 (OBJECT_LANDING_LIGHT_WITH_DYNAMITE_IN_IT) nonexistent ($FC).
    DB ACT_OP_DESTROY,OBJECT_ID_TANK ; 93B6: ACT_DESTROY - Make object 17 (OBJECT_TANK) nonexistent ($FC).
    DB ACT_OP_GOTO,ROOM_ID_LANDING_CLEARING ; 93B8: ACT_GOTO - Set current room to room 32 (ROOM_LANDING_CLEARING); continue actions without
    ; redisplaying yet.
    DB ACT_OP_CREATE,OBJECT_ID_TANK ; 93BA: ACT_CREATE - Place object 17 (OBJECT_TANK) in the current room.
    DB ACT_OP_GOTO,ROOM_ID_CONTROL_HUT ; 93BC: ACT_GOTO - Set current room to room 34 (ROOM_CONTROL_HUT); continue actions without
    ; redisplaying yet.
    DB ACT_OP_AUTO ; 93BE: ACT_AUTO - Finish list and restart automatic rules.

; Print the target question and resume automatic processing without writing puzzle state. Action list selected by inferred matching rule $8F80; observed command steps 89.
; Actions:
; 1. Print message 46: "INTO WHAT? / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8F80.
ACTIONS_ASK_TORCH_TARGET:
    DB ACT_OP_MESSAGE,MSG_ID_ASK_TARGET_CONTAINER ; 93BF: ACT_MESSAGE - Print message 46: "INTO WHAT? / ".
    DB ACT_OP_AUTO ; 93C1: ACT_AUTO - Finish list and restart automatic rules.

; Print the opening response and create door object 41 on the platform. Action list selected by inferred matching rule $8F86; observed command steps 90.
; Actions:
; 1. Print message 52: "A DOOR TO THE SOUTH SLIDES OPEN / ".
; 2. Place object 41 (OBJECT_DOOR_TO_SOUTH) in the current room.
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8F86.
ACTIONS_OPEN_PANEL_DOOR:
    DB ACT_OP_MESSAGE,MSG_ID_PLATFORM_DOOR_SLIDES_OPEN ; 93C2: ACT_MESSAGE - Print message 52: "A DOOR TO THE SOUTH SLIDES OPEN / ".
    DB ACT_OP_CREATE,OBJECT_ID_DOOR_TO_SOUTH ; 93C4: ACT_CREATE - Place object 41 (OBJECT_DOOR_TO_SOUTH) in the current room.
    DB ACT_OP_AUTO ; 93C6: ACT_AUTO - Finish list and restart automatic rules.

; Move to corridor room 39 and redisplay. Action list selected by inferred matching rule $8F8C; observed command steps 91.
; Actions:
; 1. Set current room to room 39 (ROOM_MAIN_CORRIDOR); continue actions without redisplaying yet.
; 2. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8F8C, $8F92.
ACTIONS_ENTER_MAIN_CORRIDOR:
    DB ACT_OP_GOTO,ROOM_ID_MAIN_CORRIDOR ; 93C7: ACT_GOTO - Set current room to room 39 (ROOM_MAIN_CORRIDOR); continue actions without
    ; redisplaying yet.
    DB ACT_OP_REDESCRIBE ; 93C9: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Clear pending, latch that the offer was answered and acknowledge with OK.
; Actions:
; 1. Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
; 2. Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
; 3. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8F98.
ACTIONS_DECLINE_SAFE_COMBINATION:
    DB ACT_OP_CLEAR_FLAG,VAR_ID_SAFE_COMBINATION_PENDING ; 93CA: ACT_CLEAR_FLAG - Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
    DB ACT_OP_SET_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 93CC: ACT_SET_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
    DB ACT_OP_OK ; 93CE: ACT_OK - Print OK; finish list and restart automatic rules.

; Latch the prompt, show the entry instruction, set pending and seed the event counter with $FF. The next prompt advances it to zero. Action list selected by inferred matching rule $8F9E; observed command steps 94.
; Actions:
; 1. Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
; 2. Print message 54: "PRINT THE FOUR NUMBERS / ".
; 3. Set variable 13 (SAFE_COMBINATION_PENDING) to 255 ($FF).
; 4. Set variable 4 (TURN_EVENT_COUNTER) to 255 ($FF).
; 5. Finish list and restart automatic rules.
; Referenced by rules: $8F9E.
ACTIONS_START_SAFE_COMBINATION_ATTEMPT:
    DB ACT_OP_SET_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 93CF: ACT_SET_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
    DB ACT_OP_MESSAGE,MSG_ID_ASK_FOR_FOUR_SAFE_DIGITS ; 93D1: ACT_MESSAGE - Print message 54: "PRINT THE FOUR NUMBERS / ".
    DB ACT_OP_SET_FLAG,VAR_ID_SAFE_COMBINATION_PENDING ; 93D3: ACT_SET_FLAG - Set variable 13 (SAFE_COMBINATION_PENDING) to 255 ($FF).
    DB ACT_OP_SET_FLAG,VAR_ID_TURN_EVENT_COUNTER ; 93D5: ACT_SET_FLAG - Set variable 4 (TURN_EVENT_COUNTER) to 255 ($FF).
    DB ACT_OP_AUTO ; 93D7: ACT_AUTO - Finish list and restart automatic rules.

; Clear pending, replace the safe and place the briefcase in the room. On repeat, CREATE moves a held briefcase into the room without updating HELD_COUNT. Confirmed in MCP. Action list selected by inferred matching rule $8FA4; observed command steps 95.
; Actions:
; 1. Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
; 2. Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
; 3. Print message 55: "THE SAFE DOOR SWINGS OPEN / ".
; 4. Make object 25 (OBJECT_FOUR_NUMBER_SAFE) nonexistent ($FC).
; 5. Place object 32 (OBJECT_OPEN_SAFE) in the current room.
; 6. Place object 23 (OBJECT_BRIEFCASE) in the current room.
; 7. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8FA4.
ACTIONS_OPEN_SAFE_WITH_CORRECT_COMBINATION:
    DB ACT_OP_SET_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 93D8: ACT_SET_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
    DB ACT_OP_CLEAR_FLAG,VAR_ID_SAFE_COMBINATION_PENDING ; 93DA: ACT_CLEAR_FLAG - Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
    DB ACT_OP_MESSAGE,MSG_ID_SAFE_DOOR_OPENS ; 93DC: ACT_MESSAGE - Print message 55: "THE SAFE DOOR SWINGS OPEN / ".
    DB ACT_OP_DESTROY,OBJECT_ID_FOUR_NUMBER_SAFE ; 93DE: ACT_DESTROY - Make object 25 (OBJECT_FOUR_NUMBER_SAFE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_OPEN_SAFE ; 93E0: ACT_CREATE - Place object 32 (OBJECT_OPEN_SAFE) in the current room.
    DB ACT_OP_CREATE,OBJECT_ID_BRIEFCASE ; 93E2: ACT_CREATE - Place object 23 (OBJECT_BRIEFCASE) in the current room.
    DB ACT_OP_REDESCRIBE ; 93E4: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Clear pending, retain the prompt latch, print the failure response and request another command.
; Actions:
; 1. Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
; 2. Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
; 3. Print message 56: "THE SAFE HAS NOT OPENED / ".
; 4. Finish list, increment TURN_EVENT_COUNTER and prompt for another command.
; Referenced by rules: $7B10.
ACTIONS_EXPIRE_SAFE_COMBINATION_ATTEMPT:
    DB ACT_OP_SET_FLAG,VAR_ID_SAFE_PROMPT_HANDLED ; 93E5: ACT_SET_FLAG - Set variable 12 (SAFE_PROMPT_HANDLED) to 255 ($FF).
    DB ACT_OP_CLEAR_FLAG,VAR_ID_SAFE_COMBINATION_PENDING ; 93E7: ACT_CLEAR_FLAG - Set variable 13 (SAFE_COMBINATION_PENDING) to 0 ($00).
    DB ACT_OP_MESSAGE,MSG_ID_SAFE_STAYS_CLOSED ; 93E9: ACT_MESSAGE - Print message 56: "THE SAFE HAS NOT OPENED / ".
    DB ACT_OP_TELL ; 93EB: ACT_TELL - Finish list, increment TURN_EVENT_COUNTER and prompt for another command.

; Drop and remove the closed briefcase, then put the loose plans and opened case in the room.
; Actions:
; 1. Drop object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
; 2. Make object 23 (OBJECT_BRIEFCASE) nonexistent ($FC).
; 3. Place object 24 (OBJECT_SECRET_PLANS) in the current room.
; 4. Place object 46 (OBJECT_OPEN_BRIEFCASE) in the current room.
; 5. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8FAA.
ACTIONS_OPEN_BRIEFCASE_AND_REVEAL_PLANS:
    DB ACT_OP_DROP,OBJECT_ID_BRIEFCASE ; 93EC: ACT_DROP - Drop object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_BRIEFCASE ; 93EE: ACT_DESTROY - Make object 23 (OBJECT_BRIEFCASE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_SECRET_PLANS ; 93F0: ACT_CREATE - Place object 24 (OBJECT_SECRET_PLANS) in the current room.
    DB ACT_OP_CREATE,OBJECT_ID_OPEN_BRIEFCASE ; 93F2: ACT_CREATE - Place object 46 (OBJECT_OPEN_BRIEFCASE) in the current room.
    DB ACT_OP_REDESCRIBE ; 93F4: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Drop both pieces before removing them and creating the closed case. If the second DROP fails, the first DROP has already changed the game state.
; Actions:
; 1. Drop object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
; 2. Drop object 46 (OBJECT_OPEN_BRIEFCASE) (inventory checks can end this list early).
; 3. Make object 24 (OBJECT_SECRET_PLANS) nonexistent ($FC).
; 4. Make object 46 (OBJECT_OPEN_BRIEFCASE) nonexistent ($FC).
; 5. Place object 23 (OBJECT_BRIEFCASE) in the current room.
; 6. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8FB0.
ACTIONS_REPACK_PLANS_IN_BRIEFCASE:
    DB ACT_OP_DROP,OBJECT_ID_SECRET_PLANS ; 93F5: ACT_DROP - Drop object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
    DB ACT_OP_DROP,OBJECT_ID_OPEN_BRIEFCASE ; 93F7: ACT_DROP - Drop object 46 (OBJECT_OPEN_BRIEFCASE) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_SECRET_PLANS ; 93F9: ACT_DESTROY - Make object 24 (OBJECT_SECRET_PLANS) nonexistent ($FC).
    DB ACT_OP_DESTROY,OBJECT_ID_OPEN_BRIEFCASE ; 93FB: ACT_DESTROY - Make object 46 (OBJECT_OPEN_BRIEFCASE) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_BRIEFCASE ; 93FD: ACT_CREATE - Place object 23 (OBJECT_BRIEFCASE) in the current room.
    DB ACT_OP_REDESCRIBE ; 93FF: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 57: "THEY DESCRIBES PLANS FOR A / MASSIVE INVASION / ".
; 2. Finish list and restart automatic rules.
; Referenced by rules: $8FB6.
ACTIONS_SAY_THEY_DESCRIBES_PLANS_FOR_A_MASSIVE_INVASION_9400:
    DB ACT_OP_MESSAGE,MSG_ID_PLANS_DESCRIBE_INVASION ; 9400: ACT_MESSAGE - Print message 57: "THEY DESCRIBES PLANS FOR A / MASSIVE INVASION / ".
    DB ACT_OP_AUTO ; 9402: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8FBC; observed command steps 98.
; Actions:
; 1. Make object 26 (OBJECT_COLONEL_WORKING) nonexistent ($FC).
; 2. Place object 45 (OBJECT_DEAD_COLONEL) in the current room.
; 3. Print message 60: "HE FALLS TO THE GROUND DYING / ".
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8FBC.
ACTIONS_9403_SHOOT_COLONEL:
    DB ACT_OP_DESTROY,OBJECT_ID_COLONEL_WORKING ; 9403: ACT_DESTROY - Make object 26 (OBJECT_COLONEL_WORKING) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_DEAD_COLONEL ; 9405: ACT_CREATE - Place object 45 (OBJECT_DEAD_COLONEL) in the current room.
    DB ACT_OP_MESSAGE,MSG_ID_TARGET_FALLS_DYING ; 9407: ACT_MESSAGE - Print message 60: "HE FALLS TO THE GROUND DYING / ".
    DB ACT_OP_AUTO ; 9409: ACT_AUTO - Finish list and restart automatic rules.

; Action list selected by inferred matching rule $8FC2; observed command steps 99.
; Actions:
; 1. Make object 29 (OBJECT_CUPBOARD) nonexistent ($FC).
; 2. Place object 47 (OBJECT_OPEN_CUPBOARD) in the current room.
; 3. Place object 48 (OBJECT_COLONELS_JACKET) in the current room.
; 4. Finish list and enter MAIN to redisplay the room, then process automatic rules.
; Referenced by rules: $8FC2.
ACTIONS_940A_OPEN_CUPBOARD:
    DB ACT_OP_DESTROY,OBJECT_ID_CUPBOARD ; 940A: ACT_DESTROY - Make object 29 (OBJECT_CUPBOARD) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_OPEN_CUPBOARD ; 940C: ACT_CREATE - Place object 47 (OBJECT_OPEN_CUPBOARD) in the current room.
    DB ACT_OP_CREATE,OBJECT_ID_COLONELS_JACKET ; 940E: ACT_CREATE - Place object 48 (OBJECT_COLONELS_JACKET) in the current room.
    DB ACT_OP_REDESCRIBE ; 9410: ACT_REDESCRIBE - Finish list and enter MAIN to redisplay the room, then process automatic
    ; rules.

; Action list selected by inferred matching rule $8FC8; observed command steps 100.
; Actions:
; 1. Get object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FC8.
ACTIONS_9411_GET_JACKET:
    DB ACT_OP_GET,OBJECT_ID_COLONELS_JACKET ; 9411: ACT_GET - Get object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9413: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $8FCE; observed command steps 101.
; Actions:
; 1. Wear object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
; 2. Set variable 17 (COLONEL_JACKET_WORN_LATCH) to 255 ($FF).
; 3. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FCE.
ACTIONS_9414_WEAR_JACKET:
    DB ACT_OP_WEAR,OBJECT_ID_COLONELS_JACKET ; 9414: ACT_WEAR - Wear object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
    DB ACT_OP_SET_FLAG,VAR_ID_COLONEL_JACKET_WORN_LATCH ; 9416: ACT_SET_FLAG - Set variable 17 (COLONEL_JACKET_WORN_LATCH) to 255 ($FF).
    DB ACT_OP_OK ; 9418: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Make object 27 (OBJECT_GUARD_27) nonexistent ($FC).
; 2. Place object 44 (OBJECT_DEAD_GUARD) in the current room.
; 3. Print message 60: "HE FALLS TO THE GROUND DYING / ".
; 4. Finish list and restart automatic rules.
; Referenced by rules: $8FD4.
ACTIONS_DESTROY_GUARD_27_9419:
    DB ACT_OP_DESTROY,OBJECT_ID_GUARD_27 ; 9419: ACT_DESTROY - Make object 27 (OBJECT_GUARD_27) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_DEAD_GUARD_44 ; 941B: ACT_CREATE - Place object 44 (OBJECT_DEAD_GUARD) in the current room.
    DB ACT_OP_MESSAGE,MSG_ID_TARGET_FALLS_DYING ; 941D: ACT_MESSAGE - Print message 60: "HE FALLS TO THE GROUND DYING / ".
    DB ACT_OP_AUTO ; 941F: ACT_AUTO - Finish list and restart automatic rules.

; Replace the live operator with the dead operator and set the removal flag.
; Actions:
; 1. Print message 60: "HE FALLS TO THE GROUND DYING / ".
; 2. Make object 28 (OBJECT_FLIGHT_OPERATOR) nonexistent ($FC).
; 3. Place object 30 (OBJECT_DEAD_FLIGHT_OPERATOR) in the current room.
; 4. Set variable 16 (FLIGHT_OPERATOR_REMOVED) to 255 ($FF).
; 5. Finish list and restart automatic rules.
; Referenced by rules: $8FDA.
ACTIONS_SHOOT_FLIGHT_OPERATOR:
    DB ACT_OP_MESSAGE,MSG_ID_TARGET_FALLS_DYING ; 9420: ACT_MESSAGE - Print message 60: "HE FALLS TO THE GROUND DYING / ".
    DB ACT_OP_DESTROY,OBJECT_ID_FLIGHT_OPERATOR ; 9422: ACT_DESTROY - Make object 28 (OBJECT_FLIGHT_OPERATOR) nonexistent ($FC).
    DB ACT_OP_CREATE,OBJECT_ID_DEAD_FLIGHT_OPERATOR ; 9424: ACT_CREATE - Place object 30 (OBJECT_DEAD_FLIGHT_OPERATOR) in the current room.
    DB ACT_OP_SET_FLAG,VAR_ID_FLIGHT_OPERATOR_REMOVED ; 9426: ACT_SET_FLAG - Set variable 16 (FLIGHT_OPERATOR_REMOVED) to 255 ($FF).
    DB ACT_OP_AUTO ; 9428: ACT_AUTO - Finish list and restart automatic rules.

; Print the crash and enter the ending flow.
; Actions:
; 1. Print message 65: "THE ENGINE BURST INTO LIFE,AND THE / HELICOPTER RISES WHERE IT CRASHES /
; INTO THE CEILING AND EXPLODES.YOU / ARE DEAD / ".
; 2. End current game at retry flow (used for success and death).
; Referenced by rules: $8FE0.
ACTIONS_HELICOPTER_CEILING_CRASH:
    DB ACT_OP_MESSAGE,MSG_ID_HELICOPTER_CRASHES_INTO_CEILING ; 9429: ACT_MESSAGE - Print message 65: "THE ENGINE BURST INTO LIFE,AND THE / HELICOPTER RISES WHERE
    ; IT CRASHES / INTO THE CEILING AND EXPLODES.YOU / ARE DEAD / ".
    DB ACT_OP_END_GAME ; 942B: ACT_END_GAME - End current game at retry flow (used for success and death).

; Print the takeoff and ceiling-opening text, then change to room 48 and run automatic rules. Action list selected by inferred matching rule $8FE6; observed command steps 108.
; Actions:
; 1. Print message 66: "THE ENGINE BURST INTO LIFE, AND AS / IT RISES YOU SEE THE CEILING ABOVE /
; YOU SLIDING OPEN / ".
; 2. Set current room to room 48 (ROOM_AIR_ABOVE_VOLCANO); continue actions without redisplaying
; yet.
; 3. Finish list and restart automatic rules.
; Referenced by rules: $8FE6.
ACTIONS_HELICOPTER_TAKEOFF:
    DB ACT_OP_MESSAGE,MSG_ID_HELICOPTER_TAKES_OFF_AS_CEILING_OPENS ; 942C: ACT_MESSAGE - Print message 66: "THE ENGINE BURST INTO LIFE, AND AS / IT RISES YOU SEE THE
    ; CEILING ABOVE / YOU SLIDING OPEN / ".
    DB ACT_OP_GOTO,ROOM_ID_AIR_ABOVE_VOLCANO ; 942E: ACT_GOTO - Set current room to room 48 (ROOM_AIR_ABOVE_VOLCANO); continue actions without
    ; redisplaying yet.
    DB ACT_OP_AUTO ; 9430: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 3 (OBJECT_MATCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FEC.
ACTIONS_DROP_MATCH_9431:
    DB ACT_OP_DROP,OBJECT_ID_MATCH ; 9431: ACT_DROP - Drop object 3 (OBJECT_MATCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9433: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FF2.
ACTIONS_DROP_BRANCH_9434:
    DB ACT_OP_DROP,OBJECT_ID_BRANCH ; 9434: ACT_DROP - Drop object 4 (OBJECT_BRANCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9436: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FF8.
ACTIONS_DROP_ROPE_9437:
    DB ACT_OP_DROP,OBJECT_ID_ROPE ; 9437: ACT_DROP - Drop object 7 (OBJECT_ROPE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9439: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $8FFE.
ACTIONS_DROP_PLASTIC_EXPLOSIVE_943A:
    DB ACT_OP_DROP,OBJECT_ID_PLASTIC_EXPLOSIVE ; 943A: ACT_DROP - Drop object 9 (OBJECT_PLASTIC_EXPLOSIVE) (inventory checks can end this list
    ; early).
    DB ACT_OP_OK ; 943C: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $9004.
ACTIONS_DROP_LUCKY_BEADS_943D:
    DB ACT_OP_DROP,OBJECT_ID_LUCKY_BEADS ; 943D: ACT_DROP - Drop object 16 (OBJECT_LUCKY_BEADS) (inventory checks can end this list early).
    DB ACT_OP_OK ; 943F: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 19 (OBJECT_PEN_LIGHT_TORCH) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $900A.
ACTIONS_DROP_PEN_LIGHT_TORCH_9440:
    DB ACT_OP_DROP,OBJECT_ID_PEN_LIGHT_TORCH ; 9440: ACT_DROP - Drop object 19 (OBJECT_PEN_LIGHT_TORCH) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9442: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 20 (OBJECT_GUN) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $9010.
ACTIONS_DROP_GUN_9443:
    DB ACT_OP_DROP,OBJECT_ID_GUN ; 9443: ACT_DROP - Drop object 20 (OBJECT_GUN) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9445: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 21 (OBJECT_KNIFE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $9016.
ACTIONS_DROP_KNIFE_9446:
    DB ACT_OP_DROP,OBJECT_ID_KNIFE ; 9446: ACT_DROP - Drop object 21 (OBJECT_KNIFE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9448: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $901C.
ACTIONS_DROP_BRIEFCASE_9449:
    DB ACT_OP_DROP,OBJECT_ID_BRIEFCASE ; 9449: ACT_DROP - Drop object 23 (OBJECT_BRIEFCASE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 944B: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $9022.
ACTIONS_DROP_SECRET_PLANS_944C:
    DB ACT_OP_DROP,OBJECT_ID_SECRET_PLANS ; 944C: ACT_DROP - Drop object 24 (OBJECT_SECRET_PLANS) (inventory checks can end this list early).
    DB ACT_OP_OK ; 944E: ACT_OK - Print OK; finish list and restart automatic rules.

; DROP then DESTROY object 48. MCP sampled $FD while worn, room 48 after DROP, and $FC after DESTROY. The historical jacket latch stays set.
; Actions:
; 1. Drop object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
; 2. Make object 48 (OBJECT_COLONELS_JACKET) nonexistent ($FC).
; 3. Print OK; finish list and restart automatic rules.
; Referenced by rules: $9028.
ACTIONS_JETTISON_COLONELS_JACKET:
    DB ACT_OP_DROP,OBJECT_ID_COLONELS_JACKET ; 944F: ACT_DROP - Drop object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_COLONELS_JACKET ; 9451: ACT_DESTROY - Make object 48 (OBJECT_COLONELS_JACKET) nonexistent ($FC).
    DB ACT_OP_OK ; 9453: ACT_OK - Print OK; finish list and restart automatic rules.

; Action list selected by inferred matching rule $902E; observed command steps 107.
; Actions:
; 1. Drop object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $902E.
ACTIONS_9454_REMOVE_JACKET:
    DB ACT_OP_DROP,OBJECT_ID_COLONELS_JACKET ; 9454: ACT_DROP - Drop object 48 (OBJECT_COLONELS_JACKET) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9456: ACT_OK - Print OK; finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Print message 35: "IT LIGHTS AND THEN DIES / ".
; 2. Drop object 3 (OBJECT_MATCH) (inventory checks can end this list early).
; 3. Make object 3 (OBJECT_MATCH) nonexistent ($FC).
; 4. Finish list and restart automatic rules.
; Referenced by rules: $9034.
ACTIONS_SAY_IT_LIGHTS_AND_THEN_DIES_9457:
    DB ACT_OP_MESSAGE,MSG_ID_MATCH_LIGHTS_AND_DIES ; 9457: ACT_MESSAGE - Print message 35: "IT LIGHTS AND THEN DIES / ".
    DB ACT_OP_DROP,OBJECT_ID_MATCH ; 9459: ACT_DROP - Drop object 3 (OBJECT_MATCH) (inventory checks can end this list early).
    DB ACT_OP_DESTROY,OBJECT_ID_MATCH ; 945B: ACT_DESTROY - Make object 3 (OBJECT_MATCH) nonexistent ($FC).
    DB ACT_OP_AUTO ; 945D: ACT_AUTO - Finish list and restart automatic rules.

; Action bytecode; effects below follow execution order.
; Actions:
; 1. Drop object 46 (OBJECT_OPEN_BRIEFCASE) (inventory checks can end this list early).
; 2. Print OK; finish list and restart automatic rules.
; Referenced by rules: $903A.
ACTIONS_DROP_OPEN_BRIEFCASE_945E:
    DB ACT_OP_DROP,OBJECT_ID_OPEN_BRIEFCASE ; 945E: ACT_DROP - Drop object 46 (OBJECT_OPEN_BRIEFCASE) (inventory checks can end this list early).
    DB ACT_OP_OK ; 9460: ACT_OK - Print OK; finish list and restart automatic rules.

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Surviving aligned fragment of message 39 (MESSAGE_TRUCK_PULLS_ROCK_AWAY, $8305).
RESIDUAL_TEXT_ROCK_AWAY_FRAGMENT:
    DB "HE ROCK AWAY",$0D ; 9461
    DB $00 ; 946E

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 40 (MESSAGE_TUNNEL_TO_SOUTH, $8341).
RESIDUAL_TEXT_TUNNEL_SOUTH:
    DB "TO THE SOUTH THERE IS A TUNNEL",$0D ; 946F
    DB $00 ; 948E

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 41 (MESSAGE_WALKED_INTO_TUNNEL_ROCK, $8361).
RESIDUAL_TEXT_WALKED_INTO_ROCK:
    DB "I HAVE JUST WALKED INTO THE ROCK",$0D ; 948F
    DB $00 ; 94B0

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 42 (MESSAGE_TUNNEL_DARK_AND_DAMP, $8383).
RESIDUAL_TEXT_DARK_PASSAGE:
    DB "THE PASSAGE IS DARK AND DAMP",$0D ; 94B1
    DB $00 ; 94CE

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 43 (MESSAGE_SIGN_DANGER_BELOW, $83A1).
RESIDUAL_TEXT_DANGER_BELOW:
    DB "IT SAYS ",$22,"DANGER BELOW",$22,$0D ; 94CF
    DB $00 ; 94E6

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 44 (MESSAGE_CONTROL_SWITCH_CLICKS, $83B9).
RESIDUAL_TEXT_SWITCH_CLICKS:
    DB "THE SWITCH CLICKS ACROSS",$0D ; 94E7
    DB $00 ; 9500

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 45 (MESSAGE_LANDING_BULB_BREAKS, $83D3).
RESIDUAL_TEXT_BULB_SMASHES:
    DB "THE BULB POPS OUT AND SMASHES ON",$0D ; 9501
    DB "THE ROCKY GROUND",$0D ; 9522
    DB $00 ; 9533

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 46 (MESSAGE_ASK_TARGET_CONTAINER, $8406).
RESIDUAL_TEXT_INTO_WHAT:
    DB "INTO WHAT?",$0D ; 9534
    DB $00 ; 953F

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 47 (MESSAGE_LANDING_BULB_IN_WAY, $8412).
RESIDUAL_TEXT_BULB_IN_WAY:
    DB "I CAN'T, THE BULB IS IN THE WAY",$0D ; 9540
    DB $00 ; 9560

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 48 (MESSAGE_LANDING_LIGHT_EXPLOSION_ENDING, $8433).
RESIDUAL_TEXT_DYNAMITE_DEATH:
    DB "THERE IS AN ENORMOUS EXPLOSION AS THE",$0D ; 9561
    DB "DYNAMITE EXPLODES. YOU ARE DEAD",$0D ; 9587
    DB $00 ; 95A7

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 49 (MESSAGE_TANK_DIVERTED_BY_EXPLOSION, $847A).
RESIDUAL_TEXT_EXPLOSION_TANK_MOVING:
    DB "THERE IS A BIG EXPLOSION AND YOU HEAR",$0D ; 95A8
    DB "THE SOUND OF A TANK MOVING",$0D ; 95CE
    DB $00 ; 95E9

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 50 (MESSAGE_PATROLLING_TANK_TO_SOUTH, $84BC).
RESIDUAL_TEXT_PATROLLING_TANK:
    DB "TO THE SOUTH I SEE A PATROLLING TANK",$0D ; 95EA
    DB $00 ; 960F

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 51 (MESSAGE_TANK_SHELL_ENDING, $84E2).
RESIDUAL_TEXT_TANK_SHELL_DEATH:
    DB "THE TANK HAS FIRED A SHELL THAT LANDS",$0D ; 9610
    DB "UNDER YOU AND EXPLODES.",$0D ; 9636
    DB "YOU ARE DEAD",$0D ; 964E
    DB $00 ; 965B

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 52 (MESSAGE_PLATFORM_DOOR_SLIDES_OPEN, $852E).
RESIDUAL_TEXT_SOUTH_DOOR_OPENS:
    DB "A DOOR TO THE SOUTH SLIDES OPEN",$0D ; 965C
    DB $00 ; 967C

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 53 (MESSAGE_ASK_TO_ENTER_SAFE_COMBINATION, $854F).
RESIDUAL_TEXT_COMBINATION_PROMPT:
    DB "DO YOU WANT TO ENTER A FOUR FIGURE",$0D ; 967D
    DB "COMBINATION",$0D ; 96A0
    DB $00 ; 96AC

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 54 (MESSAGE_ASK_FOR_FOUR_SAFE_DIGITS, $857F).
RESIDUAL_TEXT_PRINT_FOUR_NUMBERS:
    DB "PRINT THE FOUR NUMBERS",$0D ; 96AD
    DB $00 ; 96C4

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 55 (MESSAGE_SAFE_DOOR_OPENS, $8597).
RESIDUAL_TEXT_SAFE_OPENS:
    DB "THE SAFE DOOR SWINGS OPEN",$0D ; 96C5
    DB $00 ; 96DF

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 56 (MESSAGE_SAFE_STAYS_CLOSED, $85B2).
RESIDUAL_TEXT_SAFE_CLOSED:
    DB "THE SAFE HAS NOT OPENED",$0D ; 96E0
    DB $00 ; 96F8

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Same text with different line breaks from message 57 (MESSAGE_PLANS_DESCRIBE_INVASION, $85CB).
RESIDUAL_TEXT_INVASION_PLANS:
    DB "THEY DESCRIBES PLANS FOR A MASSIVE",$0D ; 96F9
    DB "INVASION",$0D ; 971C
    DB $00 ; 9725

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 58 (MESSAGE_COLONEL_LOOKS_UP_IN_SURPRISE, $85F8).
RESIDUAL_TEXT_COLONEL_SURPRISED:
    DB "HE LOOKS UP IN SURPRISE",$0D ; 9726
    DB $00 ; 973E

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 59 (MESSAGE_COLONEL_SHOOTS_PLAYER, $8611).
RESIDUAL_TEXT_COLONEL_SHOOTS:
    DB "THE COLONEL HAS PULLED A PISTOL FROM",$0D ; 973F
    DB "HIS JACKET AND SHOT YOU",$0D ; 9764
    DB $00 ; 977C

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 60 (MESSAGE_TARGET_FALLS_DYING, $864F).
RESIDUAL_TEXT_FALLS_DYING:
    DB "HE FALLS TO THE GROUND DYING",$0D ; 977D
    DB $00 ; 979A

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 61 (MESSAGE_GUARD_SHOOTS_PLAYER, $866D).
RESIDUAL_TEXT_GUARD_SHOOTS:
    DB "THE GUARD SPINS AROUND AND SHOOTS YOU",$0D ; 979B
    DB $00 ; 97C1

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 62 (MESSAGE_NPC_SALUTES_PLAYER, $8694).
RESIDUAL_TEXT_SALUTES:
    DB "HE STANDS UP AND SALUTES YOU",$0D ; 97C2
    DB $00 ; 97DF

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 63 (MESSAGE_FLIGHT_OPERATOR_LOOKS_UP_IN_HORROR, $86B2).
RESIDUAL_TEXT_OPERATOR_HORROR:
    DB "THE FLIGHT OPERATOR LOOKS UP IN HORROR",$0D ; 97E0
    DB $00 ; 9807

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Same text with different line breaks from message 64 (MESSAGE_FLIGHT_OPERATOR_ESCAPES, $86DA).
RESIDUAL_TEXT_OPERATOR_ESCAPES:
    DB "THE OPERATOR RUSHES FOR THE DOOR AND",$0D ; 9808
    DB "ESCAPES",$0D ; 982D
    DB $00 ; 9835

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Same text with different line breaks from message 65 (MESSAGE_HELICOPTER_CRASHES_INTO_CEILING, $8708).
RESIDUAL_TEXT_HELICOPTER_CEILING_CRASH:
    DB "THE ENGINE BURST INTO LIFE,AND THE",$0D ; 9836
    DB "HELICOPTER RISES WHERE IT CRASHES INTO",$0D ; 9859
    DB "THE CEILING AND EXPLODES.YOU ARE DEAD",$0D ; 9880
    DB $00 ; 98A6

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Same text with different line breaks from message 66 (MESSAGE_HELICOPTER_TAKES_OFF_AS_CEILING_OPENS, $8779).
RESIDUAL_TEXT_CEILING_OPENS:
    DB "THE ENGINE BURST INTO LIFE, AND AS IT",$0D ; 98A7
    DB "RISES YOU SEE THE CEILING ABOVE YOU",$0D ; 98CD
    DB "SLIDING OPEN",$0D ; 98F1
    DB $00 ; 98FE

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 67 (MESSAGE_CARRIER_SIGHTED_TO_SOUTH, $87D1).
RESIDUAL_TEXT_CARRIER_IN_DISTANCE:
    DB "IN THE DISTANCE TO THE SOUTH, THROUGH",$0D ; 98FF
    DB "THE CLOUD, YOU SEE AN AIRCRAFT CARRIER",$0D ; 9925
    DB $00 ; 994C

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Same text with different line breaks from message 68 (MESSAGE_HELICOPTER_LOST_IN_CLOUD, $881F).
RESIDUAL_TEXT_FUEL_EXHAUSTED:
    DB "YOU ARE LOST IN THICK CLOUD. YOUR",$0D ; 994D
    DB "BLADES SLOW DOWN AS THE FUEL GAUGE DROPSAND YOU PLUNGE TO THE GR" ; 996F
    DB "OUND DYING IN",$0D ; 99AF
    DB "THE EXPLOSION",$0D ; 99BD
    DB $00 ; 99CB

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 69 (MESSAGE_HARRIERS_LAUNCHED_FROM_CARRIER, $889E).
RESIDUAL_TEXT_HARRIERS_LAUNCHED:
    DB "HARRIERS HAVE BEEN LAUNCHED FROM THE AIRCRAFT CARRIER",$0D ; 99CC
    DB $00 ; 9A02

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 70 (MESSAGE_HARRIER_PILOT_WAVES, $88D5).
RESIDUAL_TEXT_PILOT_WAVES:
    DB "ONE OF THE PILOTS WAVES AND THEY RETURN TO THE CARRIER",$0D ; 9A03
    DB $00 ; 9A3A

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 71 (MESSAGE_HARRIER_MISSILE_ENDING, $890D).
RESIDUAL_TEXT_MISSILE_DEATH:
    DB "TO YOUR HORROR A BEAM OF FIRE",$0D ; 9A3B
    DB "APPROACHES YOUR HELICOPTER. WITH",$0D ; 9A59
    DB "AN ENORMOUSE EXPLOSION THE MISSILE",$0D ; 9A7A
    DB "DESTROYS YOU. YOU ARE DEAD",$0D ; 9A9D
    DB $00 ; 9AB8

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 72 (MESSAGE_CARRIER_DECK_CHEERING, $898B).
RESIDUAL_TEXT_CHEERING_SAILORS:
    DB "THE DECK IS COVERED WITH CHEERING",$0D ; 9AB9
    DB "SAILORS",$0D ; 9ADB
    DB $00 ; 9AE3

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 73 (MESSAGE_BRIEFCASE_REVEALS_SECRET_PLANS, $89B6).
RESIDUAL_TEXT_BRIEFCASE_PLANS:
    DB "THE BRIEFCASE IS OPENED TO REVEAL",$0D ; 9AE4
    DB "SECRET PLANS",$0D ; 9B06
    DB $00 ; 9B13

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 74 (MESSAGE_MISSION_SUCCESS, $89E6).
RESIDUAL_TEXT_MISSION_SUCCESS:
    DB "THE SECRET PLANS ARE OF GREAT MILITARY",$0D ; 9B14
    DB "IMPORTANCE. WELL DONE ON YOUR SUCCESS",$0D ; 9B3B
    DB "AND SKILL.",$00 ; 9B61

; 42 zero bytes after the terminator of residual message 74 and before residual message 75. Matches the primary gap at $8A3E.
RESIDUAL_MESSAGE_ZERO_FILL:
    DS 42,$00 ; 9B6C: captured zero fill

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 75 (MESSAGE_CAPTAIN_REPORTS_MISSION_FAILURE, $8A68).
RESIDUAL_TEXT_MISSION_FAILURE:
    DB "THE CAPTAIN WALKS UP AND INFORMS YOU",$0D ; 9B96
    DB "THAT YOU HAVE FAILED IN YOUR TASK,YOU",$0D ; 9BBB
    DB "HAVE NOT SUCCEEDED IN YOUR ADVENTURE",$0D ; 9BE1
    DB "BUT ONLY YOU CAN FIND OUT WHY",$0D ; 9C06
    DB $00 ; 9C24

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 76 (MESSAGE_CANNOT_MOVE_OR_SEE_TYPO_VARIANT, $8AF7).
RESIDUAL_TEXT_CANNOT_MOVE_OR_SEE:
    DB "I ACN'T MOVE AND I CAN'T SEE",$0D ; 9C25
    DB $00 ; 9C42

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 77 (MESSAGE_ANTI_AIRCRAFT_GUN_ENDING, $8B15).
RESIDUAL_TEXT_ANTI_AIRCRAFT_DEATH:
    DB "THE ANTI AIRCRAFT GUN STARTS FIRING.",$0D ; 9C43
    DB "SUDDENLY YOUR WING BREAKS AND YOU",$0D ; 9C68
    DB "PLUNGE TO THE GROUND, DEAD",$0D ; 9C8A
    DB $00 ; 9CA5

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 78 (MESSAGE_HIT_HEAD_ON_FUSELAGE, $8B78).
RESIDUAL_TEXT_HIT_FUSELAGE:
    DB "I'VE HIT MY HEAD ON THE FUSELAGE",$0D ; 9CA6
    DB $00 ; 9CC7

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 79 (MESSAGE_PARACHUTE_SMOTHERING, $8B9A).
RESIDUAL_TEXT_PARACHUTE_SMOTHERING:
    DB "THE PARACHUTE IS SMOTHERING ME",$0D ; 9CC8
    DB $00 ; 9CE7

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 80 (MESSAGE_HINT_NO_SMOKING, $8BBA).
RESIDUAL_TEXT_NO_SMOKING:
    DB "NO SMOKING",$0D ; 9CE8
    DB $00 ; 9CF3

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 81 (MESSAGE_HINT_DONT_BE_A_HERO, $8BC6).
RESIDUAL_TEXT_DONT_BE_HERO:
    DB "DON'T BE A HERO",$0D ; 9CF4
    DB $00 ; 9D04

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 82 (MESSAGE_HINT_KEEP_TRUCKING, $8BD7).
RESIDUAL_TEXT_KEEP_TRUCKING:
    DB "KEEP ON TRUCKING",$0D ; 9D05
    DB $00 ; 9D16

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Different wording in the aligned position for message 83 (MESSAGE_HINT_WOMAN_WANTS_PRESENT, $8BE9).
RESIDUAL_TEXT_DONT_GIVE_HER_ONE:
    DB "DON'T JUST GIVE HER ONE",$0D ; 9D17
    DB $00 ; 9D2F

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 84 (MESSAGE_HINT_ROUGH_SEA, $8C02).
RESIDUAL_TEXT_ROUGH_SEA:
    DB "THE SEA LOOKS ROUGH",$0D ; 9D30
    DB $00 ; 9D44

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 85 (MESSAGE_HINT_BE_CAREFUL, $8C17).
RESIDUAL_TEXT_BE_CAREFULL:
    DB "BE CAREFULL",$0D ; 9D45
    DB $00 ; 9D51

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 86 (MESSAGE_HINT_DONT_SHOOT, $8C24).
RESIDUAL_TEXT_DONT_SHOOT:
    DB "DON'T SHOOT",$0D ; 9D52
    DB $00 ; 9D5E

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 87 (MESSAGE_HINT_WASTE_HIM, $8C31).
RESIDUAL_TEXT_WASTE_HIM:
    DB "WASTE HIM",$0D ; 9D5F
    DB $00 ; 9D69

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 88 (MESSAGE_HINT_DRAW_A_MAP, $8C3C).
RESIDUAL_TEXT_DRAW_MAP:
    DB "TRY DRAWING A MAP",$0D ; 9D6A
    DB $00 ; 9D7C

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 89 (MESSAGE_GROUND_APPROACHING_FAST, $8C4F).
RESIDUAL_TEXT_GROUND_APPROACHING:
    DB "I SEE THE GROUND APPROACHING VERY FAST",$0D ; 9D7D
    DB $00 ; 9DA4

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 90 (MESSAGE_TOO_DARK_TO_SEE, $8C77).
RESIDUAL_TEXT_TOO_DARK:
    DB "IT'S TOO DARK. I CAN'T SEE ANYTHING",$0D ; 9DA5
    DB $00 ; 9DC9

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Byte-identical copy of message 91 (MESSAGE_INTERESTING_DARK_CORNER, $8C9C).
RESIDUAL_TEXT_DARK_CORNER:
    DB "THERE IS A DARK CORNER WHICH LOOKS",$0D ; 9DCA
    DB "INTERESTING",$0D ; 9DED
    DB $00 ; 9DF9

; Captured/residual text; no execution reference established. Printable run outside decoded instructions, pointer tables and bytecode; reachability unproven. Surviving aligned fragment of message 92 (MESSAGE_MINE_SHAFT_UNDER_ROCK, $8CCC).
RESIDUAL_TEXT_THERE_FRAGMENT:
    DB "THERE" ; 9DFA

; Little-endian word naming the entry immediately after it. No established consumer.
RESIDUAL_INTERRUPT_STYLE_POINTER:
    DW RESIDUAL_INTERRUPT_STYLE_ENTRY ; 9DFF: target word; use unproven

; Save HL, DE, BC and AF, then compare captured Spectrum ERR-NR at $5C3A with $FF. Both branches were tested in isolation. The original caller is unresolved.
RESIDUAL_INTERRUPT_STYLE_ENTRY:
    PUSH HL                                ; 9E01: E5
    PUSH DE                                ; 9E02: D5
    PUSH BC                                ; 9E03: C5
    PUSH AF                                ; 9E04: F5
    LD A,(CAPTURED_BASIC_ERROR_NUMBER)     ; 9E05: 3A 3A 5C
    CP $FF                                 ; 9E08: FE FF
    NOP                                    ; 9E0A: 00
    NOP                                    ; 9E0B: 00
    NOP                                    ; 9E0C: 00
    NOP                                    ; 9E0D: 00
    JR NZ,RESIDUAL_REPEAT_PRINT_FROM_LOADER ; 9E0E: 20 07

; When ERR-NR equals $FF, restore the register pairs and jump to $0038. MCP confirmed that the stack pointer returns to its entry value.
RESIDUAL_RESTORE_AND_CHAIN_TO_VECTOR:
    POP AF                                 ; 9E10: F1
    POP BC                                 ; 9E11: C1
    POP DE                                 ; 9E12: D1
    POP HL                                 ; 9E13: E1
    JP $0038                               ; 9E14: C3 38 00

; For other ERR-NR values, leave the four saved pairs on the stack and repeatedly pass the bytes at $9E1F to PRINT_STRING. MCP verified the loop and the terminating zero at $9E2D.
RESIDUAL_REPEAT_PRINT_FROM_LOADER:
    LD HL,RESIDUAL_RELOCATE_GAME           ; 9E17: 21 1F 9E
    CALL PRINT_STRING                      ; 9E1A: CD 26 69
    JR RESIDUAL_REPEAT_PRINT_FROM_LOADER   ; 9E1D: 18 F8

; Relocated copy of the loader itself. The $59C3 entry is within its source block at $1770, so its 14 bytes land here during LDIR. Confirmed in MCP.
RESIDUAL_RELOCATE_GAME:
    LD HL,$1770                            ; 9E1F: 21 70 17
    LD DE,RELOCATED_IMAGE_ZERO_PREAMBLE    ; 9E22: 11 CC 5B
    LD BC,$4362                            ; 9E25: 01 62 43
    LDIR                                   ; 9E28: ED B0
    JP CPC_ENTRY                           ; 9E2A: C3 41 9E
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 9E2D ................
    DB $00,$00,$00,$00 ; 9E3D ....

; ------------------------------------------------------------------------
; CPC_ENTRY - Enter the relocated CPC game and start initialization.
;
; Loader destination entry; six NOPs precede JP INIT at $9E47.
; ------------------------------------------------------------------------
CPC_ENTRY:
    NOP                                    ; 9E41: 00
    NOP                                    ; 9E42: 00
    NOP                                    ; 9E43: 00
    NOP                                    ; 9E44: 00
    NOP                                    ; 9E45: 00
    NOP                                    ; 9E46: 00
    JP INIT                                ; 9E47: C3 2C 5E
    DB $00,$00,$00,$00,$00,$00 ; 9E4A ......

; ------------------------------------------------------------------------
; CPC_PUTCH - Write a character to the screen.
; Input: A is the character or CPC control code.
; Preserves: AF, BC, DE, HL and IX.
; Notes: Uses firmware TXT_OUTPUT. A carriage return also emits LF then
; CR.
;
; Preserve IX/HL/DE/BC/AF; write $FF to $5C8C; TXT OUTPUT; add LF/CR on
; carriage return.
; ------------------------------------------------------------------------
CPC_PUTCH:
    PUSH IX                                ; 9E50: DD E5
    PUSH HL                                ; 9E52: E5
    PUSH DE                                ; 9E53: D5
    PUSH BC                                ; 9E54: C5
    PUSH AF                                ; 9E55: F5
    LD HL,CPC_TEXT_OUTPUT_WORKSPACE_BYTE   ; 9E56: 21 8C 5C
    LD (HL),$FF                            ; 9E59: 36 FF
    CALL TXT_OUTPUT                        ; 9E5B: CD 5A BB
    POP AF                                 ; 9E5E: F1
    PUSH AF                                ; 9E5F: F5
    CP $0D                                 ; 9E60: FE 0D
    CALL Z,CPC_NEWLINE                     ; 9E62: CC 70 9E
    POP AF                                 ; 9E65: F1
    POP BC                                 ; 9E66: C1
    POP DE                                 ; 9E67: D1
    POP HL                                 ; 9E68: E1
    POP IX                                 ; 9E69: DD E1
    RET                                    ; 9E6B: C9
    DB $00,$00,$00,$00 ; 9E6C ....

; ------------------------------------------------------------------------
; CPC_NEWLINE - Move screen output to the beginning of the next line.
; Result: Outputs LF then CR; A returns as $0D.
;
; Emit LF then CR using TXT OUTPUT; A returns $0D.
; ------------------------------------------------------------------------
CPC_NEWLINE:
    LD A,$0A                               ; 9E70: 3E 0A
    CALL TXT_OUTPUT                        ; 9E72: CD 5A BB
    LD A,$0D                               ; 9E75: 3E 0D
    CALL TXT_OUTPUT                        ; 9E77: CD 5A BB
    RET                                    ; 9E7A: C9

; ------------------------------------------------------------------------
; CPC_GETCH - Wait for a character from the CPC keyboard.
; Result: A is the firmware character code.
; Preserves: BC, DE, HL and IX.
;
; Preserve IX/HL/DE/BC around firmware KM WAIT CHAR; character returned in
; A.
; ------------------------------------------------------------------------
CPC_GETCH:
    PUSH IX                                ; 9E7B: DD E5
    PUSH HL                                ; 9E7D: E5
    PUSH DE                                ; 9E7E: D5
    PUSH BC                                ; 9E7F: C5
    CALL KM_WAIT_CHAR                      ; 9E80: CD 06 BB
    POP BC                                 ; 9E83: C1
    POP DE                                 ; 9E84: D1
    POP HL                                 ; 9E85: E1
    POP IX                                 ; 9E86: DD E1
    RET                                    ; 9E88: C9

; ------------------------------------------------------------------------
; CPC_STRING_NEWLINE - Handle a newline marker encountered while printing
; a string.
; Input: A is the byte being examined.
; Notes: Zero and CR emit a newline; other values return without output.
;
; Compare A to zero/CR; output LF/CR for these values. Used by
; PRINT_STRING.
; ------------------------------------------------------------------------
CPC_STRING_NEWLINE:
    CP $00                                 ; 9E89: FE 00
    JR Z,CPC_STRING_EMIT_NEWLINE           ; 9E8B: 28 03
    CP $0D                                 ; 9E8D: FE 0D
    RET NZ                                 ; 9E8F: C0

; Shared zero/CR branch of CPC_STRING_NEWLINE; output LF then CR through TXT_OUTPUT and return. PRINT_STRING itself handles zero before calling this helper.
CPC_STRING_EMIT_NEWLINE:
    LD A,$0A                               ; 9E90: 3E 0A
    CALL TXT_OUTPUT                        ; 9E92: CD 5A BB
    LD A,$0D                               ; 9E95: 3E 0D
    CALL TXT_OUTPUT                        ; 9E97: CD 5A BB
    RET                                    ; 9E9A: C9
    DB $00,$00 ; 9E9B ..

; ------------------------------------------------------------------------
; CPC_SET_MODE - Select 40-column text mode and clear the screen.
; Notes: Calls SCR_SET_MODE with mode 1; this also resets firmware text
; windows.
;
; Set mode 1 (40 columns) through SCR SET MODE, which also clears screen.
; ------------------------------------------------------------------------
CPC_SET_MODE:
    LD A,$01                               ; 9E9D: 3E 01
    CALL SCR_SET_MODE                      ; 9E9F: CD 0E BC
    RET                                    ; 9EA2: C9
    DB $00,$00,$00 ; 9EA3 ...

; ------------------------------------------------------------------------
; CPC_LINE_END - Write a character followed by a newline.
; Input: A is the character.
; Result: A returns as zero.
; Notes: MCP verified X, LF, CR for a normal character. With CR, CPC_PUTCH
; adds its own LF and CR before this routine appends another LF and CR. No
; decoded caller has been identified.
;
; Pass the character to CPC_PUTCH, append LF and CR via TXT_OUTPUT, and
; return A=0. The normal path and double newline for CR were verified in
; MCP.
; ------------------------------------------------------------------------
CPC_LINE_END:
    CALL CPC_PUTCH                         ; 9EA6: CD 50 9E
    LD A,$0A                               ; 9EA9: 3E 0A
    CALL TXT_OUTPUT                        ; 9EAB: CD 5A BB
    LD A,$0D                               ; 9EAE: 3E 0D
    CALL TXT_OUTPUT                        ; 9EB0: CD 5A BB
    LD A,$00                               ; 9EB3: 3E 00
    RET                                    ; 9EB5: C9

; ------------------------------------------------------------------------
; CPC_CAS_WRITE - Write one block of saved-game data to cassette.
; Input: IX points to data; DE is the byte count; A is the sync character.
; Result: Firmware returns carry set on success. In MCP, IX advanced to
; the byte after the source block.
; Notes: The MCP firmware reported success with no tape inserted. See
; analysis/runtime.md.
;
; Copy IX to HL then call firmware CAS WRITE. Return the firmware's
; registers and flags.
; ------------------------------------------------------------------------
CPC_CAS_WRITE:
    PUSH IX                                ; 9EB6: DD E5
    POP HL                                 ; 9EB8: E1
    CALL CAS_WRITE                         ; 9EB9: CD 9E BC
    RET                                    ; 9EBC: C9

; ------------------------------------------------------------------------
; CPC_CAS_READ - Read one block of saved-game data from cassette.
; Input: IX points to the destination; DE is the byte count; A is the
; expected sync character.
; Result: Firmware returns carry set on success. The caller saves IX.
; Notes: The ROM stores the requested byte count and checks the CRC over
; the full segment. MCP confirmed a CRC error can occur after the
; requested bytes have been stored.
;
; Copy IX to HL then call firmware CAS READ. Return the firmware's
; registers and flags.
; ------------------------------------------------------------------------
CPC_CAS_READ:
    PUSH IX                                ; 9EBD: DD E5
    POP HL                                 ; 9EBF: E1
    CALL CAS_READ                          ; 9EC0: CD A1 BC
    RET                                    ; 9EC3: C9
    DB $00 ; 9EC4 .

; ------------------------------------------------------------------------
; INSTRUCTIONS - Show the game title, credits and mission briefing, then
; wait for a key.
;
; Clear screen; print title, CPC credits and mission; tail-call GETCH.
; ------------------------------------------------------------------------
INSTRUCTIONS:
    CALL CLEAR_SCREEN                      ; 9EC5: CD 07 69
    LD HL,WELCOME_TEXT                     ; 9EC8: 21 6E 66
    CALL PRINT_STRING                      ; 9ECB: CD 26 69
    LD HL,CPC_CREDITS                      ; 9ECE: 21 DD 9E
    CALL PRINT_STRING                      ; 9ED1: CD 26 69
    LD HL,MISSION_TEXT                     ; 9ED4: 21 9A 66
    CALL PRINT_STRING                      ; 9ED7: CD 26 69
    JP GETCH                               ; 9EDA: C3 98 68

; Artic Computing 1982 / Converted By Dollarsoft 1985; zero-terminated.
CPC_CREDITS:
    DB $0D ; 9EDD
    DB $0D ; 9EDE
    DB "(C) Artic Computing, 1982",$0D ; 9EDF
    DB "Converted By Dollarsoft, 1985",$0D ; 9EF9
    DB $0D ; 9F17
    DB $00 ; 9F18
    DB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 9F19 ................
    DB $00,$00,$00,$00,$00 ; 9F29 .....
