NAME = ft_nm
PATH_SRC = sources
PATH_OBJ = objects

SRC = main.c
OBJ = $(SRC:%.c=$(PATH_OBJ)/%.o)

CPPFLAGS = -Iincludes
CFLAGS = -Wall -Wextra -Werror -std=c17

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

.PHONY: all clean fclean re

-include $(OBJ:.o=.d)
