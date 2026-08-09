PREFIX ?= /etc/grub.d
ENV_FILE ?= .env

# Include .env file if it exists
ifneq ($(wildcard $(ENV_FILE)),)
    include $(ENV_FILE)
    export
endif

# Default fallback values
PART_UUID ?= YOUR_PARTITION_UUID_HERE
LIVECD_REL_DIR ?= /livecd

.PHONY: all build install uninstall clean help

all: build

build: 42_livecd

42_livecd: 42_livecd.in $(wildcard $(ENV_FILE))
	@if [ "$(PART_UUID)" = "YOUR_PARTITION_UUID_HERE" ] || [ -z "$(PART_UUID)" ]; then \
		echo "Error: PART_UUID is not set." >&2; \
		echo "Please create a .env file from .env.sample and set your partition UUID." >&2; \
		exit 1; \
	fi
	@echo "Building 42_livecd with PART_UUID=$(PART_UUID) and LIVECD_REL_DIR=$(LIVECD_REL_DIR)..."
	@sed -e 's|@PART_UUID@|$(PART_UUID)|g' \
	     -e 's|@LIVECD_REL_DIR@|$(LIVECD_REL_DIR)|g' \
	     42_livecd.in > 42_livecd
	@chmod +x 42_livecd
	@echo "Successfully generated 42_livecd."

install: build
	@echo "Installing 42_livecd to $(DESTDIR)$(PREFIX)/42_livecd..."
	install -d $(DESTDIR)$(PREFIX)
	install -m 755 42_livecd $(DESTDIR)$(PREFIX)/42_livecd
	@echo "Installation complete."
	@echo "Run 'sudo grub-mkconfig -o /boot/grub/grub.cfg' or 'sudo update-grub' to update GRUB."

uninstall:
	@echo "Removing $(DESTDIR)$(PREFIX)/42_livecd..."
	rm -f $(DESTDIR)$(PREFIX)/42_livecd
	@echo "Uninstallation complete."
	@echo "Run 'sudo grub-mkconfig -o /boot/grub/grub.cfg' or 'sudo update-grub' to update GRUB."

clean:
	rm -f 42_livecd

help:
	@echo "livecd-grub-d Makefile instructions:"
	@echo "  make build      - Generate 42_livecd from template using .env settings"
	@echo "  make install    - Install 42_livecd to /etc/grub.d/ (requires root/sudo)"
	@echo "  make uninstall  - Remove 42_livecd from /etc/grub.d/ (requires root/sudo)"
	@echo "  make clean      - Remove generated 42_livecd script"
