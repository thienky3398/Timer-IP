.PHONY: sim wave report

sim:
	cd sim && ./run.csh

wave:
	$(MAKE) -C sim wave

report:
	cd sim && ./report.csh
