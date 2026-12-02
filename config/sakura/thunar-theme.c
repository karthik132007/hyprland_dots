/* Live style provider, loaded only in Thunar. No icon, font, blur,
 * opacity, desktop settings or unrelated GTK process properties are changed. */
#include <gtk/gtk.h>

static gchar *style_path;
static GtkCssProvider *provider;
static GFileMonitor *monitor;
static guint pending;

static void report_widget(GString *json, GtkWidget *widget, gboolean *first) {
    const gchar *type = G_OBJECT_TYPE_NAME(widget);
    if (GTK_IS_WINDOW(widget) || GTK_IS_TREE_VIEW(widget) || g_str_has_suffix(type, "IconView")) {
        GtkStyleContext *context = gtk_widget_get_style_context(widget);
        GdkRGBA *background = NULL;
        GdkRGBA foreground;
        gtk_style_context_get(context, GTK_STATE_FLAG_NORMAL, "background-color", &background, NULL);
        gtk_style_context_get_color(context, GTK_STATE_FLAG_NORMAL, &foreground);
        gchar *bg = background ? gdk_rgba_to_string(background) : g_strdup("none");
        gchar *fg = gdk_rgba_to_string(&foreground);
        g_string_append_printf(json, "%s{\"type\":\"%s\",\"background\":\"%s\",\"text\":\"%s\",\"thunar_class\":%s}",
            *first ? "" : ",", type, bg, fg, gtk_style_context_has_class(context, "thunar") ? "true" : "false");
        *first = FALSE;
        if (background) gdk_rgba_free(background);
        g_free(bg);
        g_free(fg);
    }
    if (GTK_IS_CONTAINER(widget)) {
        GList *children = gtk_container_get_children(GTK_CONTAINER(widget));
        for (GList *item = children; item; item = item->next)
            report_widget(json, GTK_WIDGET(item->data), first);
        g_list_free(children);
    }
}

static gboolean report_style(gpointer unused) {
    (void)unused;
    const gchar *path = g_getenv("SAKURA_THUNAR_REPORT");
    if (path != NULL) {
        GString *json = g_string_new("{\"widgets\":[");
        gboolean first = TRUE;
        GList *windows = gtk_window_list_toplevels();
        for (GList *item = windows; item; item = item->next)
            report_widget(json, GTK_WIDGET(item->data), &first);
        g_list_free(windows);
        g_string_append(json, "]}\n");
        g_file_set_contents(path, json->str, json->len, NULL);
        g_string_free(json, TRUE);
    }
    return G_SOURCE_REMOVE;
}

static gboolean reload_style(gpointer unused) {
    (void)unused;
    pending = 0;
    GtkCssProvider *next = gtk_css_provider_new();
    GError *error = NULL;
    if (!gtk_css_provider_load_from_path(next, style_path, &error)) {
        g_warning("Sakura Thunar palette: %s", error->message);
        g_clear_error(&error);
        g_object_unref(next);
        return G_SOURCE_REMOVE;
    }
    GdkScreen *screen = gdk_screen_get_default();
    gtk_style_context_add_provider_for_screen(screen, GTK_STYLE_PROVIDER(next), GTK_STYLE_PROVIDER_PRIORITY_USER + 2);
    if (provider != NULL) {
        gtk_style_context_remove_provider_for_screen(screen, GTK_STYLE_PROVIDER(provider));
        g_object_unref(provider);
    }
    provider = next;
    if (g_getenv("SAKURA_THUNAR_REPORT") != NULL)
        g_timeout_add(200, report_style, NULL);
    return G_SOURCE_REMOVE;
}

static void changed(GFileMonitor *watch, GFile *file, GFile *other,
                    GFileMonitorEvent event, gpointer unused) {
    (void)watch; (void)event; (void)unused;
    gchar *path = g_file_get_path(file);
    gchar *destination = other ? g_file_get_path(other) : NULL;
    if (g_strcmp0(path, style_path) == 0 || g_strcmp0(destination, style_path) == 0) {
        if (pending) g_source_remove(pending);
        pending = g_timeout_add(80, reload_style, NULL);
    }
    g_free(path);
    g_free(destination);
}

G_MODULE_EXPORT void gtk_module_init(gint *argc, gchar ***argv) {
    (void)argc; (void)argv;
    gchar *executable = g_file_read_link("/proc/self/exe", NULL);
    if (executable == NULL) return;
    gchar *program = g_path_get_basename(executable);
    gboolean thunar = g_ascii_strcasecmp(program, "thunar") == 0;
    g_free(program); g_free(executable);
    if (!thunar) return;
    const gchar *custom = g_getenv("SAKURA_THUNAR_CSS");
    style_path = custom ? g_strdup(custom) : g_build_filename(g_get_home_dir(), ".config/sakura/state/thunar.css", NULL);
    gchar *directory = g_path_get_dirname(style_path);
    GFile *folder = g_file_new_for_path(directory);
    monitor = g_file_monitor_directory(folder, G_FILE_MONITOR_WATCH_MOVES, NULL, NULL);
    if (monitor) g_signal_connect(monitor, "changed", G_CALLBACK(changed), NULL);
    g_object_unref(folder); g_free(directory);
    reload_style(NULL);
    if (g_getenv("SAKURA_THUNAR_REPORT") != NULL)
        g_timeout_add(1000, report_style, NULL);
}
