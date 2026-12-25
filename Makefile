GODOT := .local/Godot.app/Contents/MacOS/Godot
.PHONY: bootstrap dev server test lint content-check simulate export-android export-ios simulator art
bootstrap:
	npm ci
	bash tools/bootstrap.sh
	$(GODOT) --headless --path client --import
server:
	bash tools/server.sh
dev: server
	$(GODOT) --path client -- profile=$(or $(PROFILE),guest)
test: lint content-check server
	node server/tests/domain.cjs & a=$$!; node server/tests/homes.cjs & s=$$!; node server/tests/heart.cjs & z=$$!; node server/tests/health.cjs & g2=$$!; node server/tests/residents.cjs & b=$$!; node server/tests/buildings.cjs & c=$$!; node server/tests/ground.cjs & d=$$!; node server/tests/farm.cjs & e=$$!; node server/tests/life.cjs & f=$$!; node server/tests/tour.cjs & g=$$!; node server/tests/shop.cjs & h=$$!; node server/tests/nest.cjs & i=$$!; node server/tests/estate.cjs & j=$$!; node server/tests/room.cjs & k=$$!; node server/tests/shifts.cjs & l=$$!; node server/tests/safety.cjs & m=$$!; node server/tests/security.cjs & n=$$!; bash tools/shelter-share-check.sh & o=$$!; node server/tests/ads.cjs & q=$$!; node server/tests/ad-gate.mjs & r=$$!; node server/tests/companions.cjs & t=$$!; node server/tests/den.cjs & u=$$!; node server/tests/showcase.cjs & v=$$!; node server/tests/limits.cjs & w=$$!; node server/tests/odd.cjs & x=$$!; node tools/simulation/weeks.cjs & y=$$!; wait $$a && wait $$b && wait $$c && wait $$d && wait $$e && wait $$f && wait $$g && wait $$h && wait $$i && wait $$j && wait $$k && wait $$l && wait $$m && wait $$n && wait $$o && wait $$q && wait $$r && wait $$s && wait $$t && wait $$u && wait $$v && wait $$w && wait $$x && wait $$y && wait $$z && wait $$g2
	bash tools/test.sh
lint:
	node_modules/.bin/tsc --noEmit
	$(GODOT) --headless --path client --check-only --script views/harbor.gd
content-check:
	python3 tools/check.py
simulate:
	bash tools/simulate.sh 221226 10000
export-android:
	bash tools/export.sh Android
	bash tools/studio.sh
export-ios:
	bash tools/apple.sh
	bash tools/device.sh
simulator: export-ios
	bash tools/arm-sim.sh
	bash tools/simulator.sh
art:
	sh tools/pet-art.sh
	blender -b -P tools/avatar/figure.py -- only
	sh tools/avatar/all.sh cuts
	sh tools/avatar/all.sh wear
	sh tools/avatar/all.sh bits
	python3 tools/robe.py
	sh tools/village-art.sh
	sh tools/icons.sh
	sh tools/robe-icons.sh
	sh tools/portraits.sh
	sh tools/pet-icons.sh
	python3 tools/audio.py
	$(GODOT) --headless --path client --import
