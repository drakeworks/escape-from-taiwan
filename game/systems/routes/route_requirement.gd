class_name RouteRequirement
extends Resource
## One need of an escape route (WP-088, D-144): a story flag, items carried, standing with a faction, no fever, or
## the hour. [member at_departure] needs are checked only when leaving (they are not part of "ready").

enum Kind { FLAG, ITEM, STANDING, CLEAN, HOURS }

@export var kind := Kind.FLAG
## What the Routes page shows.
@export var text := ""
## FLAG: a flag, or several separated by "|" (any of them); ITEM: an item id; STANDING: a faction id;
## CLEAN: the faction whose trust waives the check ("" none); HOURS: unused.
@export var key := ""
## ITEM: how many; STANDING: the lowest standing; HOURS: "from-to" (hours, may wrap past midnight: "22-4").
@export var value := ""
## Checked only at the departure (the infection check at the gangway, the tide).
@export var at_departure := false
## ITEM: taken when Zhen leaves (fuel burnt, a price paid).
@export var consumed := false
