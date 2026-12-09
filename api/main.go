// Comando api serve o catálogo de projetos do portfólio em /api/projects.
//
// Variáveis de ambiente:
//
//	PORT             porta HTTP (padrão 8080; o Render define sozinho)
//	ALLOWED_ORIGINS  origens liberadas no CORS, separadas por vírgula
//	                 (padrão https://devdaleee-portfolio.web.app); localhost é sempre liberado
package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/DevDaleee/Porfolio/api/internal/httpx"
	"github.com/DevDaleee/Porfolio/api/internal/projects"
)

const defaultOrigin = "https://devdaleee-portfolio.web.app"

func main() {
	log := slog.New(slog.NewTextHandler(os.Stdout, nil))
	if err := run(log); err != nil {
		log.Error("api encerrada com erro", "err", err)
		os.Exit(1)
	}
}

func run(log *slog.Logger) error {
	catalog, err := projects.Load()
	if err != nil {
		return err
	}
	handler, err := newHandler(catalog, origins(), log)
	if err != nil {
		return err
	}

	srv := &http.Server{
		Addr:              ":" + env("PORT", "8080"),
		Handler:           handler,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	errCh := make(chan error, 1)
	go func() {
		log.Info("api no ar", "addr", srv.Addr, "projects", len(catalog.Projects))
		errCh <- srv.ListenAndServe()
	}()

	select {
	case err := <-errCh:
		if !errors.Is(err, http.ErrServerClosed) {
			return err
		}
		return nil
	case <-ctx.Done():
		log.Info("encerrando")
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		return srv.Shutdown(shutdownCtx)
	}
}

// newHandler monta as rotas com os middlewares.
func newHandler(c projects.Catalog, allowed []string, log *slog.Logger) (http.Handler, error) {
	ph, err := projects.NewHandler(c)
	if err != nil {
		return nil, err
	}
	mux := http.NewServeMux()
	mux.Handle("GET /api/projects", ph)
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; charset=utf-8")
		_, _ = w.Write([]byte("ok\n"))
	})
	return httpx.Logger(log, httpx.CORS(allowed, mux)), nil
}

func origins() []string {
	var out []string
	for o := range strings.SplitSeq(env("ALLOWED_ORIGINS", defaultOrigin), ",") {
		if o = strings.TrimSpace(o); o != "" {
			out = append(out, o)
		}
	}
	return out
}

func env(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
