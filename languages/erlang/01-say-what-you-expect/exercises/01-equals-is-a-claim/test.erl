-module(test).
-export([questions/0]).
-import(equals_is_a_claim, [paid_by/1, own_order/1, must_be/2, send_to/2]).

questions() -> [
    {"How was it paid?",
     fun() -> paid_by({order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}) end, card},
    {"It hasn't been paid",
     fun() -> paid_by({order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}) end,
     {crash, {unpaid, invoice}}},
    {"Who bought it for themselves?",
     fun() -> own_order({order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}) end, ann},
    {"It's for someone else",
     fun() -> own_order({order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}) end,
     {crash, {buyer, ann}}},
    {"The right number",
     fun() -> must_be(4711, {order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}) end, ok},
    {"Another number",
     fun() -> must_be(4711, {order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}) end,
     {crash, 4712}},
    {"Ann's own order goes to Bob instead",
     fun() -> send_to(bob, {order, 4711, {buyer, ann}, {ship_to, ann, {"Mill Lane 3", paris}}, {paid, card}}) end,
     {order, 4711, {buyer, ann}, {ship_to, bob, {"Mill Lane 3", paris}}, {paid, card}}},
    {"Nothing has to change",
     fun() -> send_to(bob, {order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}) end,
     {order, 4712, {buyer, ann}, {ship_to, bob, {"Dock Road 8", oslo}}, {unpaid, invoice}}}
].
