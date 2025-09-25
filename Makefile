-include package-burner.mk

# This is for testing

$(call find-package, glfw3)
$(call find-packages, vulkan sdl2)

.PHONY: all
all: