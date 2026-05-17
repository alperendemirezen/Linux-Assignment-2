
SHELL := /bin/bash
ASK   := ./ask

.PHONY: all clean

all: action.plan.md

# Phase 1 — FAN-OUT

quality.md: codebase.txt
	cat $< | $(ASK) -s "You are a code reviewer focusing on code quality." \
		"Review this codebase for readability, structure, naming conventions, and duplication. List 5 to 7 bullet points, each as: problem → suggested fix." > $@

perf.md: codebase.txt
	cat $< | $(ASK) -s "You are a performance engineer." \
		"Analyze this codebase for performance bottlenecks and inefficiencies. List 5 to 7 bullet points, each as: issue → optimization." > $@

security.md: codebase.txt
	cat $< | $(ASK) -s "You are a security analyst." \
		"Analyze this codebase for security vulnerabilities and unsafe patterns. List 5 to 7 bullet points, each as: risk → mitigation." > $@

# Phase 2 — LOCAL SUMMARIZATION

quality.sum.md: quality.md
	cat $< | $(ASK) "Compress the following code quality review into exactly 5 actionable bullet points. Keep only the most important items." > $@

perf.sum.md: perf.md
	cat $< | $(ASK) "Compress the following performance analysis into exactly 5 actionable bullet points. Keep only the most important items." > $@

security.sum.md: security.md
	cat $< | $(ASK) "Compress the following security analysis into exactly 5 actionable bullet points. Keep only the most important items." > $@

# Phase 3 — CONCAT REPORT

concatenated.md: quality.sum.md perf.sum.md security.sum.md
	@echo "## Code Quality"  >  $@
	@echo ""                 >> $@
	@cat quality.sum.md      >> $@
	@echo ""                 >> $@
	@echo "## Performance"   >> $@
	@echo ""                 >> $@
	@cat perf.sum.md         >> $@
	@echo ""                 >> $@
	@echo "## Security"      >> $@
	@echo ""                 >> $@
	@cat security.sum.md     >> $@

# Phase 4 — FAN-IN 1 

refined.md: concatenated.md
	cat $< | $(ASK) -s "You are a senior software engineer writing a concise report." \
		"Refine this combined report. Remove duplicates across sections and keep only high-signal issues. Maintain the three sections: Code Quality, Performance, Security." > $@

# Phase 5 — FAN-IN 2

action.plan.md: refined.md
	cat $< | $(ASK) -s "You are a tech lead creating an engineering action plan." \
		"Turn this refined report into a final Engineering Action Plan. For each item include: priority (High / Medium / Low), effort estimate (Small / Medium / Large), and a clear execution order. Format it as a numbered list sorted by priority." > $@

clean:
	rm -f quality.md perf.md security.md \
	      quality.sum.md perf.sum.md security.sum.md \
	      concatenated.md refined.md action.plan.md
