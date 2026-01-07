# Makefile para PromptManager
# Facilita la compilación, ejecución y pruebas de la aplicación

# Variables
PROJECT = PromptManager.xcodeproj
SCHEME = PromptManager
CONFIGURATION = Debug
BUILD_DIR = build
DERIVED_DATA = $(BUILD_DIR)/DerivedData

# Colores para output
GREEN = \033[0;32m
YELLOW = \033[0;33m
RED = \033[0;31m
NC = \033[0m # No Color

.PHONY: all build run test test-unit test-ui clean help open generate app

# Comando por defecto
all: help

# Muestra ayuda
help:
	@echo "$(GREEN)═══════════════════════════════════════════════════════════$(NC)"
	@echo "$(GREEN)        PromptManager - Comandos Disponibles              $(NC)"
	@echo "$(GREEN)═══════════════════════════════════════════════════════════$(NC)"
	@echo ""
	@echo "  $(YELLOW)make build$(NC)      - Compila la aplicación"
	@echo "  $(YELLOW)make run$(NC)        - Compila e inicia la aplicación"
	@echo "  $(YELLOW)make test$(NC)       - Ejecuta todas las pruebas"
	@echo "  $(YELLOW)make test-unit$(NC)  - Ejecuta solo pruebas unitarias"
	@echo "  $(YELLOW)make test-ui$(NC)    - Ejecuta solo pruebas de UI"
	@echo "  $(YELLOW)make clean$(NC)      - Limpia archivos de compilación"
	@echo "  $(YELLOW)make open$(NC)       - Abre el proyecto en Xcode"
	@echo "  $(YELLOW)make generate$(NC)   - Regenera el proyecto con XcodeGen"
	@echo "  $(YELLOW)make app$(NC)        - Crea e instala la app en /Applications"
	@echo "  $(YELLOW)make release$(NC)    - Compila versión de release"
	@echo ""

# Compila la aplicación
build:
	@echo "$(GREEN)🔨 Compilando PromptManager...$(NC)"
	@xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		build | xcpretty || xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		build
	@echo "$(GREEN)✅ Compilación completada$(NC)"

# Compila e inicia la aplicación
run: build
	@echo "$(GREEN)🚀 Iniciando PromptManager...$(NC)"
	@open "$(DERIVED_DATA)/Build/Products/$(CONFIGURATION)/PromptManager.app"

# Ejecuta todas las pruebas
test: test-unit test-ui
	@echo "$(GREEN)✅ Todas las pruebas completadas$(NC)"

# Ejecuta pruebas unitarias
test-unit:
	@echo "$(GREEN)🧪 Ejecutando pruebas unitarias...$(NC)"
	@xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		-only-testing:PromptManagerTests \
		test | xcpretty || xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		-only-testing:PromptManagerTests \
		test
	@echo "$(GREEN)✅ Pruebas unitarias completadas$(NC)"

# Ejecuta pruebas de UI
test-ui:
	@echo "$(GREEN)🖥️  Ejecutando pruebas de UI...$(NC)"
	@xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		-only-testing:PromptManagerUITests \
		test | xcpretty || xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		-only-testing:PromptManagerUITests \
		test
	@echo "$(GREEN)✅ Pruebas de UI completadas$(NC)"

# Limpia archivos de compilación
clean:
	@echo "$(YELLOW)🧹 Limpiando archivos de compilación...$(NC)"
	@rm -rf $(BUILD_DIR)
	@xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		clean 2>/dev/null || true
	@echo "$(GREEN)✅ Limpieza completada$(NC)"

# Abre el proyecto en Xcode
open:
	@echo "$(GREEN)📂 Abriendo proyecto en Xcode...$(NC)"
	@open $(PROJECT)

# Regenera el proyecto usando XcodeGen
generate:
	@echo "$(GREEN)⚙️  Regenerando proyecto con XcodeGen...$(NC)"
	@xcodegen generate
	@echo "$(GREEN)✅ Proyecto regenerado$(NC)"

# Compila versión de release
release:
	@echo "$(GREEN)📦 Compilando versión de release...$(NC)"
	@xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(DERIVED_DATA) \
		build | xcpretty || xcodebuild -project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration Release \
		-derivedDataPath $(DERIVED_DATA) \
		build
	@echo "$(GREEN)✅ Release compilado en $(DERIVED_DATA)/Build/Products/Release/$(NC)"

# Crea e instala la aplicación en /Applications
app: release
	@echo "$(GREEN)📥 Instalando PromptManager en /Applications...$(NC)"
	@cp -R "$(DERIVED_DATA)/Build/Products/Release/PromptManager.app" /Applications/
	@echo "$(GREEN)✅ PromptManager instalado en /Applications$(NC)"
	@echo "$(GREEN)💡 Puedes abrirlo desde Spotlight (Cmd+Space) o Finder$(NC)"

# Alias de app
install: app

# Muestra información del proyecto
info:
	@echo "$(GREEN)ℹ️  Información del proyecto$(NC)"
	@echo "  Proyecto: $(PROJECT)"
	@echo "  Scheme: $(SCHEME)"
	@echo "  Configuración: $(CONFIGURATION)"
	@echo "  Build Directory: $(BUILD_DIR)"
