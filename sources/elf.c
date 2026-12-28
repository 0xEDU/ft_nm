#include "nm.h"

#include <elf.h>

static bool supported_type(uint16_t type)
{
	return type == ET_REL || type == ET_EXEC || type == ET_DYN;
}

static bool decode_elf32(const t_input *input, t_elf_header *header)
{
	Elf32_Ehdr file;
	if (!valid_range(input, 0, 1, sizeof file))
		return false;
	memcpy(&file, input->data, sizeof file);
	if (file.e_version != EV_CURRENT || file.e_machine != EM_386 ||
	    !supported_type(file.e_type) || file.e_ehsize != sizeof file)
		return false;

	*header = (t_elf_header){
	    .class = ELFCLASS32,
	    .e_shoff = file.e_shoff,
	    .e_shentsize = file.e_shentsize,
	    .e_shnum = file.e_shnum,
	    .e_shstrndx = file.e_shstrndx,
	};
	return true;
}

static bool decode_elf64(const t_input *input, t_elf_header *header)
{
	Elf64_Ehdr file;
	if (!valid_range(input, 0, 1, sizeof file))
		return false;
	memcpy(&file, input->data, sizeof file);
	if (file.e_version != EV_CURRENT || file.e_machine != EM_X86_64 ||
	    !supported_type(file.e_type) || file.e_ehsize != sizeof file)
		return false;

	*header = (t_elf_header){
	    .class = ELFCLASS64,
	    .e_shoff = file.e_shoff,
	    .e_shentsize = file.e_shentsize,
	    .e_shnum = file.e_shnum,
	    .e_shstrndx = file.e_shstrndx,
	};
	return true;
}

bool decode_elf_header(const t_input *input, t_elf_header *header)
{
	if (!valid_range(input, 0, EI_NIDENT, 1))
		return false;

	const unsigned char *ident = input->data;
	if (memcmp(ident, ELFMAG, SELFMAG) != 0 || ident[EI_DATA] != ELFDATA2LSB ||
	    ident[EI_VERSION] != EV_CURRENT)
		return false;

	if (ident[EI_CLASS] == ELFCLASS32)
		return decode_elf32(input, header);
	if (ident[EI_CLASS] == ELFCLASS64)
		return decode_elf64(input, header);
	return false;
}
