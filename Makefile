NAME = ft_nm
PATH_SRC = sources
PATH_OBJ = objects

SRC = main.c cli.c input.c
OBJ = $(SRC:%.c=$(PATH_OBJ)/%.o)

CPPFLAGS = -Iincludes
CFLAGS = -Wall -Wextra -Werror -std=c23

all: $(NAME)

$(NAME): $(OBJ)
	$(CC) $(LDFLAGS) $(OBJ) $(LDLIBS) -o $@

$(PATH_OBJ)/%.o: $(PATH_SRC)/%.c
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

clean:
	$(RM) -r $(PATH_OBJ)

fclean: clean
	$(RM) $(NAME)

re: fclean
	$(MAKE) all

format:
	find $(PATH_SRC) $(wildcard includes) -type f \( -name '*.c' -o -name '*.h' \) \
		-exec clang-format -i {} +

lint:
	clang-tidy $(addprefix $(PATH_SRC)/,$(SRC)) \
		--header-filter='^(sources|includes)/' -- $(CPPFLAGS) $(CFLAGS)

test: test-cli test-symbols

test-cli: $(NAME)
	python3 tests/compare_cli.py

test-symbols: $(NAME)
	python3 tests/compare_symbols.py

.PHONY: all clean fclean re format lint test test-cli test-symbols

-include $(OBJ:.o=.d)
