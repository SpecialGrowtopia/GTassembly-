ifeq ($(origin CXX),default)
CXX := g++
endif
program := GTassembly.exe
sources := $(sort $(shell find CoreDat SourceDat Database Https librally otc -name '*.S'))
objects := $(sources:%=build/%.o)
ldflags := -Wl,--gc-sections,--dynamicbase,--nxcompat,--high-entropy-va $(if $(shell command -v ld.lld),-fuse-ld=lld)
libs    := -Llibrally -lssl -lcrypto -l:libmariadb.lib -lws2_32 -lwinmm

$(program): $(objects)
	@echo "LINK  $@"
	@$(CXX) $^ -s -o $@ $(ldflags) $(libs)

build/%.o: % $(shell find include -name '*.inc')
	@mkdir -p $(@D)
	@echo "AS    $<"
	@$(CXX) -Iinclude -c $< -o $@

.PHONY: clean
clean:
	rm -rf build
