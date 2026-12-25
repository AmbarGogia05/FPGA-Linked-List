TESTS := Debouncer_tb LinkedList_tb LinkedList_random_tb TopLevelController_tb

SRC_Debouncer_tb := sim/Debouncer_tb.v rtl/Debouncer.v
SRC_LinkedList_tb := sim/LinkedList_tb.v rtl/LinkedList.v
SRC_LinkedList_random_tb := sim/LinkedList_random_tb.v rtl/LinkedList.v
SRC_TopLevelController_tb := sim/TopLevelController_tb.v $(wildcard rtl/*.v)

include test.mk
