//
//  AppDelegate.m
//  ProyectoConsumoResponsable
//
//  Created by Guest User on 30/10/25.
//

#import "AppDelegate.h"

/*
 * ARCHIVO DE IMPLEMENTACIÓN: AppDelegate
 * ---------------------------------------
 * Este archivo .m contiene el "código real" que hace funcionar al AppDelegate.
 * Mientras que el .h es la "declaración" (qué existe),
 * el .m es la "implementación" (cómo funciona).
 */

@interface AppDelegate ()
// Aquí podrían ir propiedades privadas (que solo usa esta clase).
// En este caso, no necesitamos ninguna.
@end

@implementation AppDelegate

/*
 * applicationDidFinishLaunching
 * -----------------------------
 * Este método se llama automáticamente cuando la aplicación
 * ha terminado de inicializarse y está lista para usarse.
 * 
 * Es el momento perfecto para configurar cosas iniciales,
 * como cargar datos guardados o preparar la interfaz.
 * 
 * En nuestra app, no necesitamos inicializar nada especial aquí
 * porque el ViewController y el ConsumptionManager se encargan de eso.
 */
- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    // Insert code here to initialize your application
    NSLog(@"[AppDelegate] La aplicación ha iniciado correctamente.");
}

/*
 * applicationWillTerminate
 * ------------------------
 * Este método se llama justo antes de que la aplicación se cierre.
 * Es como una "última oportunidad" para guardar datos importantes
 * o limpiar recursos.
 * 
 * En nuestra app, los datos se guardan automáticamente cada vez
 * que registramos consumo, así que no necesitamos hacer nada aquí.
 */
- (void)applicationWillTerminate:(NSNotification *)aNotification {
    // Insert code here to tear down your application
    NSLog(@"[AppDelegate] La aplicación se está cerrando.");
}

/*
 * applicationSupportsSecureRestorableState
 * ----------------------------------------
 * Este método indica si la app puede restaurar su estado anterior
 * de forma segura cuando se vuelve a abrir.
 * 
 * Por ejemplo: si cierras la app con una ventana abierta en cierta posición,
 * al volver a abrirla, macOS intentará restaurar esa ventana tal como estaba.
 * 
 * Retornamos YES porque queremos permitir esta funcionalidad.
 */
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
    return YES;
}

@end
