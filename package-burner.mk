# Borrowed from https://github.com/jgrahamc/gmsl and modified
# https://github.com/finjosh suggested to use it, thanks to him
# ----------------------------------------------------------------------------
#
# GNU Make Standard Library (GMSL)
#
# A library of functions to be used with GNU Make's $(call) that
# provides functionality not available in standard GNU Make.
#
# Copyright (c) 2005-2025 John Graham-Cumming
#
# This file is part of GMSL
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions
# are met:
#
# Redistributions of source code must retain the above copyright
# notice, this list of conditions and the following disclaimer.
# 
# Redistributions in binary form must reproduce the above copyright
# notice, this list of conditions and the following disclaimer in the
# documentation and/or other materials provided with the distribution.
#
# Neither the name of the John Graham-Cumming nor the names of its
# contributors may be used to endorse or promote products derived from
# this software without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
# "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
# FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
# COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
# INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
# BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
# LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
# LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN
# ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.
#
# ----------------------------------------------------------------------------
# ===
[A-Z] := A B C D E F G H I J K L M N O P Q R S T U V W X Y Z #
[a-z] := a b c d e f g h i j k l m n o p q r s t u v w x y z #
[0-9] := 0 1 2 3 4 5 6 7 8 9 #
[A-F] := A B C D E F #
-rest = $(wordlist 2,$(words $1),$1)
-first = $(firstword $1)
-tr-internal = $(if $(strip $1),                                       \
                   $(call -tr-internal,                                \
		     $(call -rest,$1),                                 \
		     $(call -rest,$2),                                 \
		     $(subst $(call -first,$1),$(call -first,$2),$3)),  \
		   $3)
-tr = $(strip $(call -tr-internal,$1,$2,$3))
# ===

# Main code
PKG_CONFIG ?= pkg-config

NULL :=
-tab := $(NULL)	$(NULL)

-and = $(if $(1), $(if $(2), 1))
-not = $(if $(1),,1)
-or = $(if $(1)$(2),1)
-nand = $(call -not,$(call -and,$(1),$(2)))
-nor = $(call -not,$(call -or,$(1),$(2)))
-xor = $(if $(1),$(if $(2),,1),$(if $(2), 1))

-streq = $(if $(filter-out $(1),$(2))$(filter-out $(2),$(1)),,1)
-streq-multiword = $(if $(subst $(1),,$(2))$(subst $(2),,$(1)),,1)

-get-package-to-macro = $(subst -,_,$(call -tr,$([a-z]),$([A-Z]),$1))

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
		$(info Found $(2)$(-tab)Version: $(PACKAGE_$(1)_VERSION)),\
		$(if $(3),\
			$(error Package$(-tab)$(2) not found),\
			$(info Package$(-tab)$(2) not found) \
		)\
	)

find-package-required = $(call -find-package,$(call -get-package-to-macro,$(strip $(1))),$(strip $(1)),1)
find-package-optional = $(call -find-package,$(call -get-package-to-macro,$(strip $(1))),$(strip $(1)),0)
find-package = $(call find-package-required,$(1))

find-packages-required = $(foreach package, $(1), $(call find-package-required, $(package)))
find-packages-optional = $(foreach package, $(1), $(call find-package-optional, $(package)))
find-packages = $(call find-packages-required, $(1))