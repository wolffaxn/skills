REPO_DIR := $(CURDIR)
SKILLS_SRC := $(REPO_DIR)/skills

# Global skill directories for Antigravity and GitHub Copilot CLI
AGY_SKILLS_DIR ?= $(HOME)/.gemini/config/skills
COPILOT_SKILLS_DIR ?= $(HOME)/.agents/skills

TARGET_DIRS := $(AGY_SKILLS_DIR) $(COPILOT_SKILLS_DIR)

.PHONY: help install uninstall status validate

help:
	@echo "Available targets:"
	@echo "  make install    Symlink all skills into Antigravity and GitHub Copilot CLI"
	@echo "  make uninstall  Remove symlinks managed by this repository"
	@echo "  make status     Show installation status for each skill and tool"
	@echo "  make validate   Validate all skill directories and SKILL.md frontmatter"

install:
	@for target in $(TARGET_DIRS); do \
		mkdir -p "$$target"; \
		for skill_dir in $(SKILLS_SRC)/*; do \
			[ -f "$$skill_dir/SKILL.md" ] || continue; \
			name="$$(basename "$$skill_dir")"; \
			dst="$$target/$$name"; \
			if [ -e "$$dst" ] && [ ! -L "$$dst" ]; then \
				echo "skip (non-symlink exists): $$dst"; \
			else \
				ln -sfn "$$skill_dir" "$$dst"; \
				echo "linked: $$dst -> $$skill_dir"; \
			fi; \
		done; \
	done

uninstall:
	@for target in $(TARGET_DIRS); do \
		for skill_dir in $(SKILLS_SRC)/*; do \
			[ -f "$$skill_dir/SKILL.md" ] || continue; \
			name="$$(basename "$$skill_dir")"; \
			dst="$$target/$$name"; \
			if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$skill_dir" ]; then \
				rm "$$dst"; \
				echo "removed: $$dst"; \
			fi; \
		done; \
	done

status:
	@for target in $(TARGET_DIRS); do \
		echo "Target: $$target"; \
		for skill_dir in $(SKILLS_SRC)/*; do \
			[ -f "$$skill_dir/SKILL.md" ] || continue; \
			name="$$(basename "$$skill_dir")"; \
			dst="$$target/$$name"; \
			if [ -L "$$dst" ] && [ "$$(readlink "$$dst")" = "$$skill_dir" ]; then \
				echo "  [linked]   $$name"; \
			elif [ -e "$$dst" ] || [ -L "$$dst" ]; then \
				echo "  [conflict] $$name (exists, not linked to this repo)"; \
			else \
				echo "  [missing]  $$name"; \
			fi; \
		done; \
	done

validate:
	@status=0; \
	for skill_dir in $(SKILLS_SRC)/*; do \
		[ -d "$$skill_dir" ] || continue; \
		name="$$(basename "$$skill_dir")"; \
		file="$$skill_dir/SKILL.md"; \
		if [ ! -f "$$file" ]; then \
			echo "ERROR: missing SKILL.md in $$skill_dir"; \
			status=1; \
			continue; \
		fi; \
		if awk -v expected="$$name" -v file="$$file" ' \
			BEGIN { \
				has_open = 0; has_close = 0; \
				name_count = 0; name_ok = 0; \
				desc_count = 0; desc_nonempty = 0; in_desc = 0; \
				bad_key = ""; \
			} \
			{ sub(/\r$$/, ""); } \
			NR == 1 { \
				if ($$0 == "---") { has_open = 1; next; } \
				exit 0; \
			} \
			has_open && !has_close { \
				if ($$0 == "---") { has_close = 1; in_desc = 0; exit 0; } \
				if ($$0 ~ /^[ \t]*$$/ || $$0 ~ /^[ \t]*#/) { next; } \
				if ($$0 ~ /^[ \t]+/) { \
					if (in_desc) { \
						line = $$0; gsub(/^[ \t]+|[ \t]+$$/, "", line); \
						if (line != "") desc_nonempty = 1; \
					} \
					next; \
				} \
				in_desc = 0; \
				if ($$0 ~ /^name:[ \t]*/) { \
					name_count++; \
					val = $$0; sub(/^name:[ \t]*/, "", val); sub(/[ \t]+$$/, "", val); \
					if (val == expected) name_ok = 1; \
					next; \
				} \
				if ($$0 ~ /^description:[ \t]*/) { \
					desc_count++; \
					val = $$0; sub(/^description:[ \t]*/, "", val); sub(/[ \t]+$$/, "", val); \
					if (val == "" || val ~ /^[>|][-+0-9]*$$/) { \
						in_desc = 1; \
					} else if (val != "\"\"" && val != "\047\047") { \
						desc_nonempty = 1; \
					} \
					next; \
				} \
				key = $$0; sub(/:.*/, "", key); \
				if (bad_key == "") bad_key = key; \
			} \
			END { \
				rc = 0; \
				if (!has_open) { \
					printf "ERROR: %s does not start with YAML frontmatter (---)\n", file; \
					exit 1; \
				} \
				if (!has_close) { \
					printf "ERROR: %s is missing closing YAML frontmatter delimiter (---)\n", file; \
					rc = 1; \
				} \
				if (name_count != 1 || !name_ok) { \
					printf "ERROR: %s frontmatter \047name\047 must appear once and match directory \047%s\047\n", file, expected; \
					rc = 1; \
				} \
				if (desc_count != 1) { \
					printf "ERROR: %s frontmatter \047description\047 must appear once\n", file; \
					rc = 1; \
				} else if (!desc_nonempty) { \
					printf "ERROR: %s frontmatter \047description\047 must not be empty\n", file; \
					rc = 1; \
				} \
				if (bad_key != "") { \
					printf "ERROR: %s contains unsupported frontmatter key \047%s\047 (allowed: name, description)\n", file, bad_key; \
					rc = 1; \
				} \
				exit rc; \
			} \
		' "$$file"; then \
			echo "OK: $$name"; \
		else \
			status=1; \
		fi; \
	done; \
	exit $$status
