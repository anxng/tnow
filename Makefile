.PHONY: build test race vet fmt lint lint-fix install clean

GOBIN := $(shell go env GOBIN 2>/dev/null)
ifeq ($(strip $(GOBIN)),)
GOBIN := $(shell go env GOPATH)/bin
endif
TNOW_BIN := $(GOBIN)/tnow

build:
	go build ./...

test:
	go test ./...

race:
	go test -race ./...

vet:
	go vet ./...

fmt:
	gofmt -w .

lint:
	golangci-lint run ./...

lint-fix:
	golangci-lint run --fix ./...

install:
	go install ./cmd/tnow
	@shadow="$$(command -v tnow 2>/dev/null || true)"; \
	if [ -n "$$shadow" ] && [ "$$shadow" != "$(TNOW_BIN)" ]; then \
		if [ -w "$$(dirname "$$shadow")" ]; then \
			ln -sf "$(TNOW_BIN)" "$$shadow"; \
			echo "tnow installed: $(TNOW_BIN) (updated $$shadow)"; \
		else \
			echo "error: $$shadow shadows $(TNOW_BIN); remove it or put $(GOBIN) first on PATH" >&2; \
			exit 1; \
		fi; \
	else \
		echo "tnow installed: $(TNOW_BIN)"; \
	fi

clean:
	rm -f tnow