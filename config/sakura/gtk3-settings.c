/* A process-local GtkSettings override for the scoped Sakura launcher.
 * GtkSettings application properties outrank desktop settings from the portal.
 * No dconf keys or settings in another desktop session are written.
 */
#include <gtk/gtk.h>

static void load_component_style(void) {
    gchar *executable = g_file_read_link("/proc/self/exe", NULL);
    if (executable == NULL)
        return;
    gchar *program = g_path_get_basename(executable);
    const gchar *relative = NULL;
    if (g_strcmp0(program, "wofi") == 0)
        relative = ".config/wofi/style.css";
    if (relative != NULL) {
        gchar *path = g_build_filename(g_get_home_dir(), relative, NULL);
        GtkCssProvider *provider = gtk_css_provider_new();
        GError *error = NULL;
        if (gtk_css_provider_load_from_path(provider, path, &error)) {
            /* Wofi loads at APPLICATION priority; scoped user CSS otherwise
             * paints an opaque .background over its translucent window. */
            gtk_style_context_add_provider_for_screen(gdk_screen_get_default(),
                GTK_STYLE_PROVIDER(provider), GTK_STYLE_PROVIDER_PRIORITY_USER + 1);
        } else {
            g_warning("Sakura component CSS: %s", error->message);
            g_clear_error(&error);
        }
        g_object_unref(provider);
        g_free(path);
    }
    g_free(program);
    g_free(executable);
}

G_MODULE_EXPORT void gtk_module_init(gint *argc, gchar ***argv) {
    (void)argc;
    (void)argv;
    GtkSettings *settings = gtk_settings_get_default();
    if (settings == NULL)
        return;
    g_object_set(settings,
        "gtk-font-name", "Maple Mono NF 10",
        "gtk-icon-theme-name", "MacTahoe",
        "gtk-cursor-theme-name", "Adwaita",
        "gtk-cursor-theme-size", 24,
        NULL);
    load_component_style();
}
