package projects

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/http"
)

// Handler serve o catálogo como JSON. O corpo e o ETag são calculados uma vez,
// já que o catálogo não muda enquanto o processo roda.
type Handler struct {
	body []byte
	etag string
}

// NewHandler prepara a resposta para um catálogo já validado.
func NewHandler(c Catalog) (*Handler, error) {
	body, err := json.Marshal(c)
	if err != nil {
		return nil, fmt.Errorf("projects: serializar catálogo: %w", err)
	}
	sum := sha256.Sum256(body)
	return &Handler{body: body, etag: `"` + hex.EncodeToString(sum[:8]) + `"`}, nil
}

func (h *Handler) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	hdr := w.Header()
	hdr.Set("Cache-Control", "public, max-age=300")
	hdr.Set("ETag", h.etag)
	if r.Header.Get("If-None-Match") == h.etag {
		w.WriteHeader(http.StatusNotModified)
		return
	}
	hdr.Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	if r.Method != http.MethodHead {
		_, _ = w.Write(h.body)
	}
}
