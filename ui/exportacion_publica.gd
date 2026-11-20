class_name ExportacionPublica
extends RefCounted
## Dónde guardar archivos que el usuario debe poder ver (tarjetas PNG, exportaciones JSON).
## En Android, user:// es almacenamiento privado de la app: el usuario no lo ve desde la galería ni el
## gestor de archivos. Por eso se intenta primero la carpeta pública (Imágenes/Bioentdex o
## Documentos/Bioentdex) y, si no se puede escribir ahí, se cae a la privada.

const SUBCARPETA := "Bioentdex"


## Carpetas candidatas en orden de preferencia, todas terminadas en "/".
## `sistema` es OS.SYSTEM_DIR_PICTURES, OS.SYSTEM_DIR_DOCUMENTS, etc.
static func carpetas_candidatas(sistema: OS.SystemDir, privada: String) -> PackedStringArray:
	var carpetas := PackedStringArray()
	if OS.has_feature("android"):
		var base := OS.get_system_dir(sistema)
		if not base.is_empty():
			carpetas.append(base.path_join(SUBCARPETA) + "/")
	carpetas.append(privada)
	return carpetas


## Crea la carpeta si hace falta. Devuelve true si ya existe o se creó.
static func preparar_carpeta(carpeta: String) -> bool:
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(carpeta))
	return error == OK or error == ERR_ALREADY_EXISTS


## Primer nombre libre "<prefijo>_001<extension>", "<prefijo>_002<extension>"... dentro de la carpeta.
static func siguiente_ruta(carpeta: String, prefijo: String, extension: String) -> String:
	var indice := 1
	while FileAccess.file_exists("%s%s_%03d%s" % [carpeta, prefijo, indice, extension]):
		indice += 1
	return "%s%s_%03d%s" % [carpeta, prefijo, indice, extension]


## Texto para mostrar al usuario dónde quedó el archivo.
static func descripcion_carpeta(carpeta: String) -> String:
	return "la carpeta %s de tu teléfono" % SUBCARPETA if not carpeta.begins_with("user://") else "la memoria privada de la app"
