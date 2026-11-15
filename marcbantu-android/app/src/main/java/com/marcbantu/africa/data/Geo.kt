package com.marcbantu.africa.data

import org.maplibre.android.geometry.LatLng
import kotlin.math.abs
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin
import kotlin.math.sqrt

/**
 * Geodesic helpers on the device.
 *
 * The same Chamberlain-Duquette formula as the Python service and the web
 * client, so the area shown while walking a boundary matches the area the
 * server stores on save. A planar shoelace over degrees would be wrong by
 * up to ~65% at high latitude.
 */
private const val EARTH_RADIUS_M = 6371008.8

fun geoAreaM2(points: List<LatLng>): Double {
    if (points.size < 3) return 0.0
    val ring = points + points.first()      // close the ring
    var total = 0.0
    for (i in 0 until ring.size - 1) {
        val lat1 = Math.toRadians(ring[i].latitude)
        val lat2 = Math.toRadians(ring[i + 1].latitude)
        val dLon = Math.toRadians(ring[i + 1].longitude - ring[i].longitude)
        total += dLon * (2 + sin(lat1) + sin(lat2))
    }
    return abs(total * EARTH_RADIUS_M * EARTH_RADIUS_M / 2.0)
}

fun geoAreaHa(points: List<LatLng>): Double = geoAreaM2(points) / 10_000.0

fun geoHaversineM(a: LatLng, b: LatLng): Double {
    val dLat = Math.toRadians(b.latitude - a.latitude)
    val dLon = Math.toRadians(b.longitude - a.longitude)
    val s = sin(dLat / 2) * sin(dLat / 2) +
        cos(Math.toRadians(a.latitude)) * cos(Math.toRadians(b.latitude)) * sin(dLon / 2) * sin(dLon / 2)
    return 2 * EARTH_RADIUS_M * asin(min(1.0, sqrt(s)))
}

fun geoPerimeterM(points: List<LatLng>): Double {
    if (points.size < 2) return 0.0
    var total = 0.0
    for (i in 0 until points.size - 1) total += geoHaversineM(points[i], points[i + 1])
    total += geoHaversineM(points.last(), points.first())
    return total
}
