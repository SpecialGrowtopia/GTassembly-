CC := gcc
EXE := gtassembly
ENET := librally/enet/linux
ASFLAGS := -Iinclude -I$(ENET) -I.
LDFLAGS := -s -pie -Wl,-z,relro,-z,now,-z,text,--gc-sections
LDLIBS := -lmariadb -lssl -lcrypto -lpthread
EDGES := otc/edge_first.S otc/edge_last.S
SOURCES := $(filter-out $(EDGES),$(wildcard CoreDat/*.S SourceDat/*.S Database/*.S Https/*.S otc/*.S)) $(wildcard $(ENET)/*.S)
OBJECTS := $(patsubst %.S,build/%.o,otc/edge_first.S $(SOURCES) otc/edge_last.S)

$(EXE): $(OBJECTS)
	$(CC) $(LDFLAGS) -o $@ $(OBJECTS) $(LDLIBS)

build/Https/answer.o: Https/page.html
build/Database/save.o: Database/schema.sql

build/%.o: %.S
	@mkdir -p $(@D)
	$(CC) $(ASFLAGS) -MMD -MP -c -o $@ $<

clean:
	rm -rf build $(EXE)

-include $(OBJECTS:.o=.d)
.PHONY: clean
