michacka: michacka.c
	gcc michacka.c -O2 -Wall -Wextra -o michacka -lm

test_michacka: michacka.c test_michacka.c
	gcc test_michacka.c -O2 -Wall -Wextra -o test_michacka -lm

test: michacka test_michacka
	./test_michacka

smoke: michacka
	@mkdir -p test_env/.config test_env/mus test_env/fld test_env/img test_env/vid
	@touch test_env/mus/track1.wav test_env/fld/env1.wav
	@printf 'notreallyavideo' > test_env/vid/clip.mp4
	@printf 'mus=%s/test_env/mus\nfld=%s/test_env/fld\nimg=%s/test_env/img\nvid=%s/test_env/vid\n' "$(CURDIR)" "$(CURDIR)" "$(CURDIR)" "$(CURDIR)" > test_env/.config/gram.conf
	@mkdir -p test_env/img && touch test_env/img/slide.jpg
	@GRAM_CONF=$(CURDIR)/test_env/.config/gram.conf HOME=$(CURDIR)/test_env ./michacka day 42 --parts 1 --dry-run --out test_dryrun >/dev/null
	@test -f test_dryrun_part01_music.edl -a -f test_dryrun_part01_field.edl -a -f test_dryrun_slides.edl
	@GRAM_CONF=$(CURDIR)/test_env/.config/gram.conf HOME=$(CURDIR)/test_env ./michacka day 42 --parts 1 --dry-run --video 1 --vidlayers 1 --vidcut 1.0 --out test_dryrun_vid >/dev/null
	@test -f test_dryrun_vid_vids.edl
	@echo "smoke ok: EDLs + video overlay plan generated"
	@rm -rf test_env test_dryrun_*

.PHONY: clean test smoke
clean:
	rm -f michacka test_michacka
