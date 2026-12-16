// healthcheck is a tiny probe for images without a shell.
//
// Usage: /healthcheck [URL]   (default http://127.0.0.1:9090/)
//
// Exit code 0 if the server returns any HTTP response (401/403 included,
// chproxy answers them to unauthenticated requests), 1 if it cannot be reached.
package main

import (
	"fmt"
	"net/http"
	"os"
	"time"
)

func main() {
	url := "http://127.0.0.1:9090/"
	if len(os.Args) > 1 {
		url = os.Args[1]
	}
	client := &http.Client{Timeout: 5 * time.Second}
	resp, err := client.Get(url)
	if err != nil {
		fmt.Fprintln(os.Stderr, "unhealthy:", err)
		os.Exit(1)
	}
	resp.Body.Close()
	fmt.Println("healthy:", resp.Status)
}
