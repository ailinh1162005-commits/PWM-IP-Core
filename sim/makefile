########################################
# date: 20/07/2025
# CMD run : make {optional} TESTNAME={name_of_testcase}
########################################

# Define
TB_NAME ?= testbench_pwm_ip_core
INCDIR = ../testcases/
include test.list

########################################

# cmd run: make TEST_NAME=test_xxx

all: soft_clean run

build: clean
	mkdir -p log
	vlib.exe work
	vmap.exe work work

run: 
	mkdir -p log
	vlog.exe -f rtl.f -l log/rtl.log
	vlog.exe +incdir+$(INCDIR) -f tb.f -l log/tb.log
	vsim.exe -l log/$(TEST_NAME).log -voptargs=+acc -novopt -c ${TB_NAME} -do "log -r /*;run -all;"

wave:
	vsim.exe -i -view vsim.wlf -do wave.do &

soft_clean:
	rm -rf *.ini *.log *wlf* transcript
	rm -rf ../testcases/test_case.v
	mkdir -p log
	touch ../testcases/test_case.v
	cp -rf ../testcases/$(TEST_NAME).v ../testcases/test_case.v

clean:
	rm -rf log/*
	rm -rf work
	rm -rf *.ini *.log *wlf* *.ucdb *.txt
	rm -rf transcript
	rm -rf ../testcases/test_case.v
	rm -rf regress_report.list
	rm -rf coverage/*

# cmd run: make regress_core

regress_core:
	make build
	for i in ${REGRESSION_LIST}; do \
		echo $$i ; \
		make "TEST_NAME=$$i"; \
	done
	make report TEST_LIST=tmp.lst

report:
	rm -f regress_report.list
	for i in ${REGRESSION_LIST}; do \
		echo -n $$i " : " >> regress_report.list; \
		sed -n -e '/TEST PASSED/{s/.*/PASS/;p;q;}' log/$$i.log >> regress_report.list ;\
		sed -n -e '/TEST FAILED/{s/.*/FAIL/;p;q;}' log/$$i.log >> regress_report.list ;\
	done
	cat regress_report.list

# cmd run: make run_cov TEST_NAME=test_xxx

run_cov: soft_clean
	rm -f $(TEST_NAME).ucdb
	mkdir -p log
	vlog.exe -coveropt 3 +cover +acc +incdir+$(INCDIR) -f rtl.f
	vlog.exe +incdir+$(INCDIR) -f tb.f -l log/tb.log
	vsim.exe -coverage -l log/$(TEST_NAME).log -c ${TB_NAME} -voptargs="+cover=bcesfx" -novopt -assertdebug -do "coverage save -onexit ${TEST_NAME}.ucdb; log -r /*;run -all"

gencov:
	mkdir -p coverage
	vcover.exe merge sumary.ucdb *.ucdb
	vcover.exe report sumary.ucdb -file coverage/sumary_rp.txt
	vcover.exe report -zeros -details -code bcefsx -All -codeAll sumary.ucdb -file coverage/details_rp.txt
	vcover.exe report -html sumary.ucdb -htmldir html

# cmd run: make regress_cov

regress_cov:
	make build
	for i in ${REGRESSION_LIST}; do \
		echo $$i ; \
		make run_cov "TEST_NAME=$$i"; \
	done
	make gencov
	make report