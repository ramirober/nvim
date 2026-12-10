# Config de Neovim (mínima)

Neovim 0.12 con `vim.pack`, LSP nativo y autocompletado nativo.

## Atajos

### Atajos custom

| Atajo | Acción |
|---|---|
| `<leader>p` | Buscar archivos (fzf-lua) |
| `<leader>l` | Buscar texto (grep) |
| `<leader>b` | Buffers abiertos |
| `<leader>s` | Archivos con cambios en git |
| `<leader>/` | Retomar la última búsqueda |
| `<leader>e` | Abrir / cerrar el árbol |
| `<leader>f` | Formatear (conform) |
| `<leader>o` | Ordenar los imports |
| `<leader>d` | Ver el hunk en línea (gitsigns) |
| `]h` / `[h` | Hunk siguiente / anterior |

### Atajos nativos

| Atajo | Acción |
|---|---|
| `<C-]>` / `<C-t>` | Ir a la definición / volver |
| `K` | Hover |
| `grn` | Rename |
| `gra` | Code action |
| `grr` | Referencias |
| `gri` | Implementación |
| `gO` | Símbolos del archivo |
| `<C-w>d` | Ver el diagnóstico |
| `]d` / `[d` | Diagnóstico siguiente / anterior |
| `gcc` / `gc` | Comentar la línea / la selección |
| `<C-^>` | Archivo anterior |
| `:bd` | Cerrar el buffer |
| `<C-n>` / `<C-p>` | Moverse en el autocompletado |
| `<C-y>` / `<C-e>` | Aceptar / cerrar el autocompletado |

## Actualizar todo

```vim
:lua vim.pack.update()
```

1. Neovim descarga los cambios y abre un buffer con el changelog de cada plugin.
2. Revisa los cambios:
   - `]]` / `[[`: plugin siguiente / anterior.
   - `K`: detalle del cambio debajo del cursor.
   - `gra`: acciones del plugin ("update", "skip updating").
3. Ejecuta `:write` para aplicar. Ejecuta `:quit` para cancelar.

Para deshacer una actualización mala:

```sh
git checkout nvim-pack-lock.json
```

```vim
:lua vim.pack.update(nil, { target = 'lockfile' })
```

## Adaptación desde la config anterior

### Atajos que ya no existen

| Antes | Ahora |
|---|---|
| `<leader>g` | `<C-]>` |
| `<leader>h` | `K` |
| `<leader>r` | `grn` |
| `<leader>.` | `gra` |
| `<leader>w` | `<C-w>d` |
| `<leader>,` | `]d` |
| `<leader>n` / `<leader>m` | `gcc` / `gc` |
| `<leader><leader>` | `<C-^>` |
| `<leader>t` | `<leader>e` |
| `<leader>x`, `:q` smart, `:Q`, `:Bd`, `:Wq` | `:bd`, `:q`, `:wq` |
| Tab / Enter en el autocompletado | `<C-n>` / `<C-p>` y `<C-y>` |

### Plugins que cambiaron

| Antes | Ahora |
|---|---|
| lazy.nvim (`:Lazy`) | `vim.pack` (`:lua vim.pack.update()`) |
| blink | Autocompletado nativo (`vim.lsp.completion`) |
| telescope, fff | fzf-lua |
| neo-tree | nvim-tree |
| mason-lspconfig | `vim.lsp.enable` (Mason solo instala binarios) |
| lazygit.nvim | lazygit en la terminal |
| alpha, lualine, noice, scrollbar, illuminate, indent-blankline | Nada. Usa la interfaz nativa. |
| autopairs, autotag, surround | Nada. Escribe los pares a mano. |
| supermaven, iron | Nada. |

Para recuperar un plugin, agrega una línea en `vim.pack.add` en `lua/ramiro/plugins.lua`.

### Búsqueda por subruta

| Picker | Ejemplo |
|---|---|
| Grep (`<leader>l`) | `useQuery -- projects/api/**` (`!` excluye: `-- !**/*.test.ts`) |
| Archivos (`<leader>p`) | `'projects/api/ Card` (`'` = exacto, `^` = empieza con) |
| Comando | `:FzfLua files cwd=projects/api` |
