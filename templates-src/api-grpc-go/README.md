# __TITLE__

gRPC service in Go. Generate the Go code from the proto file first (not committed):

    go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
    go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest
    mkdir -p gen/greeterpb
    protoc --go_out=gen/greeterpb --go_opt=paths=source_relative \
           --go-grpc_out=gen/greeterpb --go-grpc_opt=paths=source_relative \
           -I proto proto/service.proto
    go mod tidy
    go run ./server      # terminal 1
    go run ./client      # terminal 2
