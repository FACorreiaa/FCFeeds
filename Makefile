.PHONY: build test lint nilaway run docker

# NilAway has no releases, so this is a commit. It is a tool, never a go.mod
# dependency.
NILAWAY_VERSION := v0.0.0-20261207123437-be94db5d41cc

build:
	CGO_ENABLED=0 go build -trimpath -ldflags="-w -s" -o bin/feeds ./cmd/feeds

test:
	go test -race -count=1 ./...

lint:
	gofmt -l . && go vet ./...
	golangci-lint run

# Reports possible nil panics. Findings (exit 3) do not fail it, because NilAway
# has false positives; a crash or an out-of-memory kill does.
nilaway:
	GOBIN=$(CURDIR)/bin go install go.uber.org/nilaway/cmd/nilaway@$(NILAWAY_VERSION)
	bin/nilaway -test=false -include-pkgs=$$(go list -m) ./... || [ $$? -eq 3 ]

run: build
	mkdir -p data && FEEDS_DB_PATH=data/feeds.db FEEDS_ADDR=:8080 ./bin/feeds

docker:
	docker build -t feeds:dev .
