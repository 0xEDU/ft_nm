NAME = ft_nm
PATH_SRC = sources
PATH_OBJ = objects

SRC = main.c
OBJ = $(SRC:%.c=$(PATH_OBJ)/%.o)

CPPFLAGS = -Iincludes -Ilibft/includes
CFLAGS = -Wall -Wextra -Werror -std=c17
LIBFT = libft/libft.a

all: $(NAME)

$(NAME): $(LIBFT) $(OBJ)
	$(CC) $(LDFLAGS) $(OBJ) $(LIBFT) $(LDLIBS) -o $@

# libft compiles groups of sources in one command and requires a serial build.
$(LIBFT): FORCE
	$(MAKE) -C libft -j1

$(PATH_OBJ)/%.o: $(PATH_SRC)/%.c | $(LIBFT)
	@mkdir -p $(@D)
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c $< -o $@

clean:
	$(MAKE) -C libft clean
	$(RM) -r $(PATH_OBJ)

fclean: clean
	$(RM) $(NAME) $(LIBFT)

re: fclean
	$(MAKE) all

.PHONY: all clean fclean re
.PHONY: FORCE

-include $(OBJ:.o=.d)
