//
//  main.m
//  ProyectoConsumoResponsable
//
//  Created by Guest User on 30/10/25.
//

#import <Cocoa/Cocoa.h>

/*
 * PUNTO DE ENTRADA DE LA APLICACIÓN
 * ----------------------------------
 * Este archivo es el punto de inicio de toda aplicación macOS.
 * Es como el "motor" que arranca todo el programa.
 * 
 * main() es la primera función que se ejecuta cuando abres la app.
 * argc y argv son parámetros que permiten recibir argumentos desde la terminal.
 */

int main(int argc, const char * argv[]) {
    /*
     * @autoreleasepool
     * ----------------
     * Es un bloque especial que gestiona la memoria automáticamente.
     * En Objective-C, los objetos necesitan ser liberados de la memoria
     * cuando ya no se usan. Este "pool" lo hace automáticamente.
     * Imagina que es un "contenedor de basura" que se limpia solo.
     */
    @autoreleasepool {
        // Setup code that might create autoreleased objects goes here.
    }
    
    /*
     * NSApplicationMain()
     * -------------------
     * Esta función es la que realmente inicia la aplicación macOS.
     * Lee todos los archivos de configuración (como el Storyboard),
     * crea la ventana principal y comienza el ciclo de eventos
     * (esperar clicks, escribir texto, etc.).
     * 
     * Es como encender un carro: el motor arranca y queda esperando
     * que presiones el acelerador (interacciones del usuario).
     */
    return NSApplicationMain(argc, argv);
}
