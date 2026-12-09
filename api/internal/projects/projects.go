// Package projects carrega e serve o catálogo de projetos do portfólio.
//
// O catálogo fica em projects.json, embutido no binário. O app Flutter guarda
// uma cópia idêntica (portfolio_flutter/assets/data/projects.json) para usar
// enquanto a API não responde; um teste garante que as duas não divergem.
package projects

import (
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
)

//go:embed projects.json
var raw []byte

// Text é um texto nos dois idiomas do site.
type Text struct {
	EN string `json:"en"`
	PT string `json:"pt"`
}

// Project é um card da seção "Outros projetos".
type Project struct {
	ID         string   `json:"id"`
	Name       string   `json:"name"`
	Summary    Text     `json:"summary"`
	Stack      []string `json:"stack"`
	Thumb      string   `json:"thumb"`
	Screenshot string   `json:"screenshot,omitempty"`
	URL        string   `json:"url,omitempty"`
}

// Catalog é o documento completo servido em /api/projects.
type Catalog struct {
	Version  int       `json:"version"`
	Projects []Project `json:"projects"`
}

// Load lê e valida o catálogo embutido.
func Load() (Catalog, error) {
	return Parse(raw)
}

// Parse decodifica e valida um catálogo.
func Parse(data []byte) (Catalog, error) {
	var c Catalog
	if err := json.Unmarshal(data, &c); err != nil {
		return Catalog{}, fmt.Errorf("projects: json inválido: %w", err)
	}
	if err := c.Validate(); err != nil {
		return Catalog{}, err
	}
	return c, nil
}

// Validate confere os campos que o app precisa para desenhar cada card.
func (c Catalog) Validate() error {
	if c.Version < 1 {
		return errors.New("projects: version deve ser >= 1")
	}
	if len(c.Projects) == 0 {
		return errors.New("projects: catálogo vazio")
	}
	seen := make(map[string]bool, len(c.Projects))
	var errs []error
	for i, p := range c.Projects {
		switch {
		case p.ID == "":
			errs = append(errs, fmt.Errorf("projects[%d]: id vazio", i))
		case seen[p.ID]:
			errs = append(errs, fmt.Errorf("projects[%d]: id %q repetido", i, p.ID))
		}
		seen[p.ID] = true
		if p.Name == "" {
			errs = append(errs, fmt.Errorf("projects[%d] (%s): name vazio", i, p.ID))
		}
		if p.Summary.EN == "" || p.Summary.PT == "" {
			errs = append(errs, fmt.Errorf("projects[%d] (%s): summary precisa de en e pt", i, p.ID))
		}
		if len(p.Stack) == 0 {
			errs = append(errs, fmt.Errorf("projects[%d] (%s): stack vazia", i, p.ID))
		}
	}
	return errors.Join(errs...)
}
