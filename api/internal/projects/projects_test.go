package projects

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestLoad(t *testing.T) {
	c, err := Load()
	if err != nil {
		t.Fatalf("Load() = %v", err)
	}
	if got := len(c.Projects); got == 0 {
		t.Fatal("catálogo embutido sem projetos")
	}
}

func TestParseRejectsInvalid(t *testing.T) {
	tests := []struct {
		name, json, want string
	}{
		{"json quebrado", `{`, "json inválido"},
		{"sem version", `{"projects":[{"id":"a","name":"A","summary":{"en":"x","pt":"y"},"stack":["Go"]}]}`, "version"},
		{"vazio", `{"version":1,"projects":[]}`, "vazio"},
		{"id repetido", `{"version":1,"projects":[
			{"id":"a","name":"A","summary":{"en":"x","pt":"y"},"stack":["Go"]},
			{"id":"a","name":"B","summary":{"en":"x","pt":"y"},"stack":["Go"]}]}`, "repetido"},
		{"sem tradução", `{"version":1,"projects":[{"id":"a","name":"A","summary":{"en":"x"},"stack":["Go"]}]}`, "en e pt"},
		{"sem stack", `{"version":1,"projects":[{"id":"a","name":"A","summary":{"en":"x","pt":"y"}}]}`, "stack"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := Parse([]byte(tt.json))
			if err == nil || !strings.Contains(err.Error(), tt.want) {
				t.Fatalf("Parse() erro = %v, quer conter %q", err, tt.want)
			}
		})
	}
}

// O app Flutter usa uma cópia do catálogo enquanto a API não responde (o plano
// gratuito do Render dorme). As duas precisam ser idênticas.
func TestFlutterFallbackIsInSync(t *testing.T) {
	path := filepath.Join("..", "..", "..", "portfolio_flutter", "assets", "data", "projects.json")
	app, err := os.ReadFile(path)
	if os.IsNotExist(err) {
		t.Skip("app Flutter fora do contexto (ex.: build do Docker)")
	}
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(app, raw) {
		t.Fatalf("%s difere de internal/projects/projects.json: copie um sobre o outro", path)
	}
}
