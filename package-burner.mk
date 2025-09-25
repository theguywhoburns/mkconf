PKG_CONFIG ?= pkg-config

-and = $(if $(1), $(if $(2), 1))
-not = $(if $(1),,1)
-or = $(if $(1)$(2),1)
-nand = $(call -not,$(call -and,$(1),$(2)))
-nor = $(call -not,$(call -or,$(1),$(2)))
-xor = $(if $(1),$(if $(2),,1),$(if $(2), 1))

-streq = $(if $(filter-out $(1),$(2))$(filter-out $(2),$(1)),,1)
-streq-multiword = $(if $(subst $(1),,$(2))$(subst $(2),,$(1)),,1)

# TODO: Change this part to work purely in the makefile
-process-str = $(shell echo $(1) | tr '$(2)' '$(3)')

-get-package-to-macro = $(call -process-str, $(1), a-z-, A-Z_)

-get-package-exists = $(if $(shell $(PKG_CONFIG) --exists $(1) && echo 1), 1)
-get-package-linker-flags= $(shell $(PKG_CONFIG) --libs $(1))
-get-package-compiler-flags= $(shell $(PKG_CONFIG) --cflags $(1))
-get-package-version = $(shell $(PKG_CONFIG) --modversion $(1))

-find-package = \
	$(eval PACKAGE_$(1)_EXISTS = $(call -get-package-exists,$(2)))	\
	$(if $(call -and, $(PACKAGE_$(1)_EXISTS), ),\
		$(eval PACKAGE_$(1)_CFLAGS ?= $(call -get-package-compiler-flags,$(2)))\
		$(eval PACKAGE_$(1)_LDFLAGS ?= $(call -get-package-linker-flags,$(2)))\
		$(eval PACKAGE_$(1)_VERSION ?= $(call -get-package-version, $(2)))\
		$(info Found $(2)\tVersion: $(PACKAGE_$(1)_VERSION)),\
		$(if $(3),\
			$(error Package $(2) not found),\
			$(info Package $(2) not found) \
		)\
	)

find-package-required = $(call -find-package,$(call -get-package-to-macro,$(1)),$(1),1)
find-package-optional = $(call -find-package,$(call -get-package-to-macro,$(1)),$(1),0)
find-package = $(call find-package-required,$(1))

find-packages-required = $(foreach package, $(1), $(call find-package-required, $(package)))
find-packages-optional = $(foreach package, $(1), $(call find-package-optional, $(package)))
find-packages = $(call find-packages-required, $(1))