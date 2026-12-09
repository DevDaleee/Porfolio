package main

import (
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/DevDaleee/Porfolio/api/internal/projects"
)

func TestRoutes(t *testing.T) {
	c, err := projects.Load()
	if err != nil {
		t.Fatal(err)
	}
	h, err := newHandler(c, []string{defaultOrigin}, slog.New(slog.NewTextHandler(io.Discard, nil)))
	if err != nil {
		t.Fatal(err)
	}
	srv := httptest.NewServer(h)
	defer srv.Close()

	tests := []struct {
		method, path string
		want         int
	}{
		{http.MethodGet, "/api/projects", http.StatusOK},
		{http.MethodHead, "/api/projects", http.StatusOK},
		{http.MethodPost, "/api/projects", http.StatusMethodNotAllowed},
		{http.MethodGet, "/healthz", http.StatusOK},
		{http.MethodGet, "/nada", http.StatusNotFound},
	}
	for _, tt := range tests {
		req, _ := http.NewRequest(tt.method, srv.URL+tt.path, nil)
		res, err := http.DefaultClient.Do(req)
		if err != nil {
			t.Fatal(err)
		}
		res.Body.Close()
		if res.StatusCode != tt.want {
			t.Errorf("%s %s = %d, quer %d", tt.method, tt.path, res.StatusCode, tt.want)
		}
	}
}

func TestOrigins(t *testing.T) {
	t.Setenv("ALLOWED_ORIGINS", " https://a.dev , ,https://b.dev")
	got := origins()
	if len(got) != 2 || got[0] != "https://a.dev" || got[1] != "https://b.dev" {
		t.Fatalf("origins() = %q", got)
	}
}
