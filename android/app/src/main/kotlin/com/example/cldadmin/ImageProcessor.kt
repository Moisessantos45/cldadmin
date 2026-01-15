package com.example.cldadmin

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.util.Log
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull

/** Procesador de imágenes para optimización, conversión y manipulación. */
object ImageProcessor {
    private const val TAG = "ImageProcessor"

    /**
     * Carga un bitmap desde una ruta (content:// o file://).
     * @param context Contexto de la aplicación
     * @param path Ruta de la imagen
     * @return Bitmap o null si hay error
     */
    fun loadBitmapFromPath(context: Context, path: String): Bitmap? {
        return try {
            if (path.startsWith("content://")) {
                val uri = Uri.parse(path)
                context.contentResolver.openInputStream(uri)?.use { input ->
                    BitmapFactory.decodeStream(input)
                }
            } else {
                BitmapFactory.decodeFile(path)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error loading bitmap from: $path", e)
            null
        }
    }

    /**
     * Carga un bitmap de forma segura con muestreo para evitar OutOfMemoryError.
     * @param context Contexto de la aplicación
     * @param path Ruta de la imagen
     * @return Bitmap o null si hay error
     */
    fun loadBitmapFromPathSafe(context: Context, path: String): Bitmap? {
        return try {
            val uri = Uri.parse(path)
            val options =
                    BitmapFactory.Options().apply {
                        inJustDecodeBounds = true
                        context.contentResolver.openInputStream(uri)?.use {
                            BitmapFactory.decodeStream(it, null, this)
                        }
                        inJustDecodeBounds = false

                        inSampleSize = calculateInSampleSize(this, 2048, 2048)
                        inPreferredConfig = Bitmap.Config.ARGB_8888
                    }

            context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, options)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Safe load failed: $path", e)
            null
        }
    }

    /**
     * Decodifica una miniatura desde un InputStream.
     * @param inputStream Stream de entrada
     * @param maxSize Tamaño máximo de la miniatura
     * @return Bitmap miniatura o null si hay error
     */
    fun decodeThumbnail(inputStream: InputStream, maxSize: Int): Bitmap? {
        val options =
                BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                    BitmapFactory.decodeStream(inputStream, null, this)
                    inputStream.reset()

                    inSampleSize = calculateInSampleSize(this, maxSize, maxSize)
                    inJustDecodeBounds = false
                }
        return BitmapFactory.decodeStream(inputStream, null, options)
    }

    /**
     * Calcula el factor de muestreo adecuado para redimensionar una imagen.
     * @param options Opciones del BitmapFactory con dimensiones originales
     * @param reqWidth Ancho requerido
     * @param reqHeight Alto requerido
     * @return Factor de muestreo (inSampleSize)
     */
    fun calculateInSampleSize(options: BitmapFactory.Options, reqWidth: Int, reqHeight: Int): Int {
        val height = options.outHeight
        val width = options.outWidth
        var inSampleSize = 1

        if (height > reqHeight || width > reqWidth) {
            val halfHeight = height / 2
            val halfWidth = width / 2

            while (halfHeight / inSampleSize >= reqHeight && halfWidth / inSampleSize >= reqWidth) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }
}

/** Data class para tuplas de 4 elementos. */
data class Quadruple<A, B, C, D>(val first: A, val second: B, val third: C, val fourth: D)

/** Enumeración de formatos de imagen soportados. */
enum class ImageFormat {
    JPEG,
    PNG,
    WEBP,
    HEIF
}
