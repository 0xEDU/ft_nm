#include "nm.h"

#include <assert.h>
#include <elf.h>

static void test_truncation(t_input input)
{
	const size_t size = input.size;
	t_elf_header header;

	for (input.size = 0; input.size < size; input.size++)
		assert(!decode_elf_header(&input, &header));
}

int main(void)
{
	Elf32_Ehdr file32 = {
	    .e_ident = {ELFMAG0, ELFMAG1, ELFMAG2, ELFMAG3, ELFCLASS32, ELFDATA2LSB,
	                EV_CURRENT},
	    .e_type = ET_REL,
	    .e_machine = EM_386,
	    .e_version = EV_CURRENT,
	    .e_ehsize = sizeof file32,
	    .e_shoff = UINT32_MAX,
	    .e_shentsize = sizeof(Elf32_Shdr),
	    .e_shnum = 8,
	    .e_shstrndx = 7,
	};
	Elf64_Ehdr file64 = {
	    .e_ident = {ELFMAG0, ELFMAG1, ELFMAG2, ELFMAG3, ELFCLASS64, ELFDATA2LSB,
	                EV_CURRENT},
	    .e_type = ET_DYN,
	    .e_machine = EM_X86_64,
	    .e_version = EV_CURRENT,
	    .e_ehsize = sizeof file64,
	    .e_shoff = UINT64_MAX,
	    .e_shentsize = sizeof(Elf64_Shdr),
	    .e_shnum = 0,
	    .e_shstrndx = SHN_XINDEX,
	};
	const t_input input32 = {(unsigned char *)&file32, sizeof file32};
	const t_input input64 = {(unsigned char *)&file64, sizeof file64};
	t_elf_header header;

	test_truncation(input32);
	test_truncation(input64);

	assert(decode_elf_header(&input32, &header));
	assert(header.class == ELFCLASS32);
	assert(header.e_shoff == file32.e_shoff);
	assert(header.e_shentsize == file32.e_shentsize);
	assert(header.e_shnum == file32.e_shnum);
	assert(header.e_shstrndx == file32.e_shstrndx);

	assert(decode_elf_header(&input64, &header));
	assert(header.class == ELFCLASS64);
	assert(header.e_shoff == file64.e_shoff);
	assert(header.e_shentsize == file64.e_shentsize);
	assert(header.e_shnum == file64.e_shnum);
	assert(header.e_shstrndx == file64.e_shstrndx);

	const t_elf_header previous = header;
	file32.e_ehsize = 0;
	assert(!decode_elf_header(&input32, &header));
	assert(header.class == previous.class);
	assert(header.e_shoff == previous.e_shoff);
	assert(header.e_shentsize == previous.e_shentsize);
	assert(header.e_shnum == previous.e_shnum);
	assert(header.e_shstrndx == previous.e_shstrndx);
}
