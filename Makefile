# Documentação do código em HTML, gerada pelo Haddock.
#
#   make docs    gera a documentação em docs/haddock
#   make serve   gera e serve em http://localhost:8000 (outra porta: PORT=9000)

PACKAGE := bookshelf-core
DOCS_DIR := docs/haddock
PORT ?= 8000

HACKAGE := https://hackage.haskell.org/package

.PHONY: docs serve

# O stack deixa o HTML dentro de .stack-work, com links relativos para as
# dependências ("../base-4.20.2.0/..."). Aqui só o nosso pacote é copiado, e
# esses links passam a apontar para o Hackage.
#
# Os arquivos são sobrescritos, nunca apagados: a página de um módulo removido
# continua em docs/haddock, mas sai do índice.
docs:
	stack haddock $(PACKAGE)
	@set -e; \
	version=$$(sed -n 's/^version: *//p' $(PACKAGE)/package.yaml); \
	html="$$(stack path --local-doc-root)/$(PACKAGE)-$$version"; \
	mkdir -p $(DOCS_DIR); \
	cp -R "$$html/." $(DOCS_DIR); \
	for file in "$$html"/*.html "$$html"/*.json; do \
	  sed 's#"\.\./\([^/"]*\)/#"$(HACKAGE)/\1/docs/#g' "$$file" > "$(DOCS_DIR)/$${file##*/}"; \
	done
	@echo "Documentação em $(DOCS_DIR)/index.html"

serve: docs
	@echo "Servindo em http://localhost:$(PORT) (Ctrl+C para parar)"
	@python3 -m http.server $(PORT) --bind 127.0.0.1 --directory $(DOCS_DIR)
